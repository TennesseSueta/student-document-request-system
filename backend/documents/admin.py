
from datetime import timedelta

from django.contrib import admin
from django.core.exceptions import ValidationError
from django.utils import timezone
from django.shortcuts import render
from django.http import HttpResponseForbidden
from django.db.models import Count
from django.db.models.functions import TruncMonth

from .models import (
    DocumentRequest,
    DocumentRequestHistory,
    DocumentRequestAssignmentHistory,
    DocumentRequestAttachment,
    StudentNotification,
)


@admin.register(DocumentRequest)
class DocumentRequestAdmin(admin.ModelAdmin):

    list_display = (
        'request_number',
        'document_name',
        'student',
        'purpose',
        'number_of_copies',
        'status',
        'assigned_to',
        'release_date',
        'released_to',
        'delivery_method',
        'date_requested',
    )

    list_filter = (
        'status',
        'purpose',
        'date_requested',
        'assigned_to',
        'delivery_method',
    )

    search_fields = (
        'request_number',
        'document_name',
        'student__username',
        'student__first_name',
        'student__last_name',
        'released_to',
    )

    readonly_fields = (
        'request_number',
        'date_requested',
        'release_date',
    )

    def get_readonly_fields(self, request, obj=None):
        readonly = list(super().get_readonly_fields(request, obj))

        # Only superusers can assign or reassign personnel.
        if not request.user.is_superuser:
            readonly.append('assigned_to')

        return readonly

    def has_add_permission(self, request):
        # Document requests should be submitted by students.
        return request.user.is_superuser

    def save_model(self, request, obj, form, change):

        previous_status = None
        previous_staff = None

        if change:
            old_request = DocumentRequest.objects.get(pk=obj.pk)

            previous_status = old_request.status
            previous_staff = old_request.assigned_to

            # Server-side protection:
            # Non-superusers cannot change assigned personnel.
            if not request.user.is_superuser:
                obj.assigned_to = previous_staff

        status_changed = (
            change and previous_status != obj.status
        )

        # Require a reason when rejecting.
        if status_changed and obj.status == 'Rejected':
            if not obj.remarks or not obj.remarks.strip():
                raise ValidationError(
                    'Please provide a rejection reason in the Remarks field.'
                )

        # Validate release information.
        if obj.status == 'Released':

            if not obj.released_to or not obj.released_to.strip():
                raise ValidationError(
                    'Recipient name is required before releasing.'
                )

            valid_methods = [
                choice[0]
                for choice in DocumentRequest.RELEASE_METHOD_CHOICES
            ]

            if obj.delivery_method not in valid_methods:
                raise ValidationError(
                    'Please select a valid delivery method.'
                )

            if not obj.release_date:
                obj.release_date = timezone.now()

        super().save_model(request, obj, form, change)

        # Record status changes and create student notifications.
        if status_changed:

            history_remarks = (
                obj.remarks.strip()
                if obj.remarks
                else 'Status updated through Django Admin.'
            )

            DocumentRequestHistory.objects.create(
                document_request=obj,
                previous_status=previous_status,
                new_status=obj.status,
                performed_by=request.user,
                remarks=history_remarks
            )

            StudentNotification.objects.create(
                student=obj.student,
                document_request=obj,
                title=f"Request {obj.status}",
                message=(
                    f"Your request {obj.request_number} "
                    f"for {obj.document_name} has been updated "
                    f"to {obj.status}. {history_remarks}"
                )
            )

        # Record assignment changes only when made by an administrator.
        if (
            change
            and request.user.is_superuser
            and previous_staff != obj.assigned_to
        ):
            DocumentRequestAssignmentHistory.objects.create(
                document_request=obj,
                previous_assigned_to=previous_staff,
                assigned_to=obj.assigned_to,
                assigned_by=request.user
            )


@admin.register(DocumentRequestHistory)
class DocumentRequestHistoryAdmin(admin.ModelAdmin):

    list_display = (
        'document_request',
        'previous_status',
        'new_status',
        'performed_by',
        'date_changed',
    )

    list_filter = (
        'new_status',
        'date_changed',
    )

    search_fields = (
        'document_request__request_number',
        'document_request__document_name',
        'performed_by__username',
    )

    readonly_fields = (
        'document_request',
        'previous_status',
        'new_status',
        'performed_by',
        'remarks',
        'date_changed',
    )

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(DocumentRequestAssignmentHistory)
class DocumentRequestAssignmentHistoryAdmin(admin.ModelAdmin):

    list_display = (
        'document_request',
        'previous_assigned_to',
        'assigned_to',
        'assigned_by',
        'date_assigned',
    )

    list_filter = (
        'date_assigned',
        'assigned_to',
        'assigned_by',
    )

    search_fields = (
        'document_request__request_number',
        'document_request__document_name',
        'previous_assigned_to__username',
        'assigned_to__username',
        'assigned_by__username',
    )

    readonly_fields = (
        'document_request',
        'previous_assigned_to',
        'assigned_to',
        'assigned_by',
        'date_assigned',
    )

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(DocumentRequestAttachment)
class DocumentRequestAttachmentAdmin(admin.ModelAdmin):

    list_display = (
        'document_request',
        'file',
        'uploaded_by',
        'date_uploaded',
    )

    list_filter = (
        'date_uploaded',
    )

    search_fields = (
        'document_request__request_number',
        'file',
        'uploaded_by__username',
    )

    readonly_fields = (
        'date_uploaded',
    )


@admin.register(StudentNotification)
class StudentNotificationAdmin(admin.ModelAdmin):

    list_display = (
        'student',
        'document_request',
        'title',
        'is_read',
        'date_created',
    )

    list_filter = (
        'is_read',
        'date_created',
    )

    search_fields = (
        'student__username',
        'title',
        'message',
        'document_request__request_number',
    )

    readonly_fields = (
        'date_created',
    )


# Custom Administrator Dashboard
def dashboard_view(request):

    if not request.user.is_superuser:
        return HttpResponseForbidden(
            "Only administrators can access this dashboard."
        )

    requests = DocumentRequest.objects.all()

    statuses = [
        ('Submitted', 'submitted'),
        ('Under Verification', 'under_verification'),
        ('For Processing', 'for_processing'),
        ('Ready for Release', 'ready_for_release'),
        ('Released', 'released'),
        ('Rejected', 'rejected'),
    ]

    statistics = {
        'total': requests.count(),
    }

    for status_name, key in statuses:
        statistics[key] = requests.filter(
            status=status_name
        ).count()

    status_chart = [
        {
            'name': status_name,
            'count': statistics[key],
        }
        for status_name, key in statuses
    ]

    six_months_ago = timezone.now() - timedelta(days=180)

    monthly_requests = (
        requests.filter(date_requested__gte=six_months_ago)
        .annotate(month=TruncMonth('date_requested'))
        .values('month')
        .annotate(total=Count('id'))
        .order_by('month')
    )

    recent_requests = requests.order_by(
        '-date_requested'
    )[:8]

    context = {
        'statistics': statistics,
        'status_chart': status_chart,
        'monthly_requests': monthly_requests,
        'recent_requests': recent_requests,
    }

    return render(
        request,
        'admin/dashboard.html',
        context
    )
