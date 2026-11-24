
from django.urls import path
from .views import (
    DocumentRequestListCreateView,
    RecordsDocumentRequestListView,
    RecordsDocumentRequestStatusUpdateView,
    RecordsDocumentRequestAssignView,
    StudentDocumentRequestAttachmentUploadView,
    StudentNotificationListView,
    StudentNotificationMarkReadView,
)

urlpatterns = [
    path(
        'staff/',
        RecordsDocumentRequestListView.as_view(),
        name='staff-document-requests'
    ),
    path(
        'staff/<int:pk>/assign/',
        RecordsDocumentRequestAssignView.as_view(),
        name='staff-assign-request'
    ),
    path(
        'staff/<int:pk>/update-status/',
        RecordsDocumentRequestStatusUpdateView.as_view(),
        name='staff-update-request-status'
    ),
    path(
        '<int:pk>/attachments/',
        StudentDocumentRequestAttachmentUploadView.as_view(),
        name='upload-request-attachment'
    ),
    path(
        'notifications/',
        StudentNotificationListView.as_view(),
        name='student-notifications'
    ),
    path(
        'notifications/<int:pk>/read/',
        StudentNotificationMarkReadView.as_view(),
        name='student-notification-read'
    ),
    path(
        '',
        DocumentRequestListCreateView.as_view(),
        name='document-requests'
    ),
]
