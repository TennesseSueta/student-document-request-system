
from rest_framework import serializers

from .models import (
    DocumentRequest,
    DocumentRequestAttachment,
    StudentNotification,
)


class DocumentRequestAttachmentSerializer(serializers.ModelSerializer):

    class Meta:
        model = DocumentRequestAttachment

        fields = [
            'id',
            'document_request',
            'file',
            'uploaded_by',
            'date_uploaded',
        ]

        read_only_fields = [
            'id',
            'document_request',
            'uploaded_by',
            'date_uploaded',
        ]

    def validate_file(self, value):
        allowed_extensions = ['.pdf', '.jpg', '.jpeg', '.png']
        max_size = 5 * 1024 * 1024

        extension = value.name.lower().rsplit('.', 1)

        if (
            len(extension) < 2
            or f'.{extension[-1]}' not in allowed_extensions
        ):
            raise serializers.ValidationError(
                'Only PDF, JPG, JPEG, and PNG files are allowed.'
            )

        if value.size > max_size:
            raise serializers.ValidationError(
                'File size must not exceed 5 MB.'
            )

        return value


class DocumentRequestSerializer(serializers.ModelSerializer):

    assigned_to_username = serializers.CharField(
        source='assigned_to.username',
        read_only=True,
        allow_null=True
    )

    attachments = DocumentRequestAttachmentSerializer(
        many=True,
        read_only=True
    )

    rejection_reason = serializers.SerializerMethodField()

    def get_rejection_reason(self, obj):
        rejection = obj.history.filter(
            new_status='Rejected'
        ).order_by('-date_changed').first()

        if rejection:
            return rejection.remarks

        return None

    class Meta:
        model = DocumentRequest

        fields = [
            'id',
            'request_number',
            'document_name',
            'purpose',
            'number_of_copies',
            'preferred_date',
            'remarks',
            'rejection_reason',
            'status',
            'date_requested',
            'assigned_to',
            'assigned_to_username',
            'release_date',
            'released_to',
            'delivery_method',
            'attachments',
        ]

        read_only_fields = [
            'id',
            'request_number',
            'status',
            'date_requested',
            'assigned_to',
            'assigned_to_username',
            'release_date',
            'released_to',
            'delivery_method',
            'attachments',
            'rejection_reason',
        ]


class StudentNotificationSerializer(serializers.ModelSerializer):

    request_number = serializers.CharField(
        source='document_request.request_number',
        read_only=True
    )

    class Meta:
        model = StudentNotification

        fields = [
            'id',
            'document_request',
            'request_number',
            'title',
            'message',
            'is_read',
            'date_created',
        ]

        read_only_fields = [
            'id',
            'document_request',
            'request_number',
            'title',
            'message',
            'date_created',
        ]
