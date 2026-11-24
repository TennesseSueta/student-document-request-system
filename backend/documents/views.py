
from django.utils import timezone
from django.db import transaction
from django.shortcuts import get_object_or_404
from django.contrib.auth import get_user_model

from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser, FormParser

from .models import (
    DocumentRequest,
    DocumentRequestHistory,
    DocumentRequestAssignmentHistory,
    DocumentRequestAttachment,
    StudentNotification,
)
from .serializers import (
    DocumentRequestSerializer,
    DocumentRequestAttachmentSerializer,
    StudentNotificationSerializer,
)
from .permissions import (
    IsStudent,
    IsRecordsPersonnelOrAdministrator,
    IsAdministrator,
)


class DocumentRequestListCreateView(generics.ListCreateAPIView):
    serializer_class = DocumentRequestSerializer
    permission_classes = [IsStudent]

    def get_queryset(self):
        return DocumentRequest.objects.filter(
            student=self.request.user
        ).order_by('-date_requested')

    def perform_create(self, serializer):
        serializer.save(student=self.request.user)


class RecordsDocumentRequestListView(generics.ListAPIView):
    serializer_class = DocumentRequestSerializer
    permission_classes = [IsRecordsPersonnelOrAdministrator]

    def get_queryset(self):
        return DocumentRequest.objects.all().order_by('-date_requested')


class StudentDocumentRequestAttachmentUploadView(APIView):
    permission_classes = [IsStudent]
    parser_classes = [MultiPartParser, FormParser]

    def post(self, request, pk):
        document_request = get_object_or_404(
            DocumentRequest,
            pk=pk,
            student=request.user
        )

        serializer = DocumentRequestAttachmentSerializer(
            data=request.data
        )

        if serializer.is_valid():
            attachment = serializer.save(
                document_request=document_request,
                uploaded_by=request.user
            )

            return Response(
                DocumentRequestAttachmentSerializer(
                    attachment,
                    context={'request': request}
                ).data,
                status=status.HTTP_201_CREATED
            )

        return Response(
            serializer.errors,
            status=status.HTTP_400_BAD_REQUEST
        )


class RecordsDocumentRequestAssignView(APIView):
    permission_classes = [IsAdministrator]

    @transaction.atomic
    def patch(self, request, pk):
        document_request = get_object_or_404(
            DocumentRequest.objects.select_for_update(),
            pk=pk
        )

        assigned_to_id = request.data.get('assigned_to')

        if assigned_to_id is None:
            return Response(
                {'error': 'Assigned staff ID is required.'},
                status=status.HTTP_400_BAD_REQUEST
            )

        User = get_user_model()

        assigned_staff = User.objects.filter(
            pk=assigned_to_id,
            is_active=True,
            groups__name='Records Personnel'
        ).distinct().first()

        if assigned_staff is None:
            return Response(
                {
                    'error': (
                        'The selected user is not an active '
                        'Records Personnel account.'
                    )
                },
                status=status.HTTP_400_BAD_REQUEST
            )

        previous_staff = document_request.assigned_to

        if previous_staff == assigned_staff:
            return Response(
                {
                    'message': 'This staff member is already assigned.',
                    'request': DocumentRequestSerializer(
                        document_request
                    ).data
                },
                status=status.HTTP_200_OK
            )

        document_request.assigned_to = assigned_staff
        document_request.save(update_fields=['assigned_to'])

        DocumentRequestAssignmentHistory.objects.create(
            document_request=document_request,
            previous_assigned_to=previous_staff,
            assigned_to=assigned_staff,
            assigned_by=request.user
        )

        return Response(
            {
                'message': 'Staff assigned successfully.',
                'request': DocumentRequestSerializer(
                    document_request
                ).data
            },
            status=status.HTTP_200_OK
        )


class RecordsDocumentRequestStatusUpdateView(APIView):
    permission_classes = [IsRecordsPersonnelOrAdministrator]

    @transaction.atomic
    def patch(self, request, pk):
        document_request = get_object_or_404(
            DocumentRequest.objects.select_for_update(),
            pk=pk
        )

        new_status = request.data.get('status')
        remarks = request.data.get('remarks', '')

        allowed_transitions = {
            'Submitted': [
                'Under Verification',
                'Rejected',
            ],
            'Under Verification': [
                'For Processing',
                'Rejected',
            ],
            'For Processing': [
                'Ready for Release',
                'Rejected',
            ],
            'Ready for Release': [
                'Released',
                'Rejected',
            ],
            'Released': [],
            'Rejected': [],
        }

        if (
            not isinstance(new_status, str)
            or new_status not in allowed_transitions
        ):
            return Response(
                {'error': 'Invalid request status.'},
                status=status.HTTP_400_BAD_REQUEST
            )

        if not isinstance(remarks, str):
            return Response(
                {'error': 'Remarks must be text.'},
                status=status.HTTP_400_BAD_REQUEST
            )

        remarks = remarks.strip()
        previous_status = document_request.status

        if new_status == previous_status:
            return Response(
                {
                    'message': 'Request already has this status.',
                    'request': DocumentRequestSerializer(
                        document_request
                    ).data
                },
                status=status.HTTP_200_OK
            )

        if new_status not in allowed_transitions[previous_status]:
            return Response(
                {
                    'error': (
                        f'Cannot change status from {previous_status} '
                        f'to {new_status}.'
                    )
                },
                status=status.HTTP_400_BAD_REQUEST
            )

        if new_status == 'Rejected' and not remarks:
            return Response(
                {'error': 'A rejection reason is required.'},
                status=status.HTTP_400_BAD_REQUEST
            )

        update_fields = ['status']

        if new_status == 'Released':
            released_to = request.data.get('released_to', '')
            delivery_method = request.data.get('delivery_method', '')

            if (
                not isinstance(released_to, str)
                or not released_to.strip()
            ):
                return Response(
                    {'error': 'Recipient name is required for release.'},
                    status=status.HTTP_400_BAD_REQUEST
                )

            valid_methods = [
                choice[0]
                for choice in DocumentRequest.RELEASE_METHOD_CHOICES
            ]

            if (
                not isinstance(delivery_method, str)
                or delivery_method not in valid_methods
            ):
                return Response(
                    {'error': 'Please provide a valid delivery method.'},
                    status=status.HTTP_400_BAD_REQUEST
                )

            document_request.release_date = timezone.now()
            document_request.released_to = released_to.strip()
            document_request.delivery_method = delivery_method

            update_fields.extend([
                'release_date',
                'released_to',
                'delivery_method',
            ])

        document_request.status = new_status
        document_request.save(update_fields=update_fields)

        DocumentRequestHistory.objects.create(
            document_request=document_request,
            previous_status=previous_status,
            new_status=new_status,
            performed_by=request.user,
            remarks=remarks
        )

        # Create an in-app notification for the student.
        notification_message = (
            f"Your request {document_request.request_number} "
            f"for {document_request.document_name} has been updated "
            f"to {new_status}."
        )

        if remarks:
            notification_message += f" Remarks: {remarks}"

        StudentNotification.objects.create(
            student=document_request.student,
            document_request=document_request,
            title=f"Request {new_status}",
            message=notification_message
        )

        return Response(
            {
                'message': 'Request status updated successfully.',
                'request': DocumentRequestSerializer(
                    document_request
                ).data
            },
            status=status.HTTP_200_OK
        )
class StudentNotificationListView(generics.ListAPIView):
    serializer_class = StudentNotificationSerializer
    permission_classes = [IsStudent]

    def get_queryset(self):
        return StudentNotification.objects.filter(
            student=self.request.user
        ).order_by('-date_created')


class StudentNotificationMarkReadView(APIView):
    permission_classes = [IsStudent]

    def patch(self, request, pk):
        notification = get_object_or_404(
            StudentNotification,
            pk=pk,
            student=request.user
        )

        notification.is_read = True
        notification.save(update_fields=['is_read'])

        return Response(
            {
                'message': 'Notification marked as read.',
                'notification': StudentNotificationSerializer(
                    notification
                ).data
            },
            status=status.HTTP_200_OK
        )