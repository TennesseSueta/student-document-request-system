
from django.db import models
from django.contrib.auth.models import User


class DocumentRequest(models.Model):

    STATUS_CHOICES = [
        ('Submitted', 'Submitted'),
        ('Under Verification', 'Under Verification'),
        ('For Processing', 'For Processing'),
        ('Ready for Release', 'Ready for Release'),
        ('Released', 'Released'),
        ('Rejected', 'Rejected'),
    ]

    PURPOSE_CHOICES = [
        ('Employment', 'Employment'),
        ('Scholarship Application', 'Scholarship Application'),
        ('School Requirement', 'School Requirement'),
        ('Transfer to Another School', 'Transfer to Another School'),
        ('Personal Use', 'Personal Use'),
        ('Other', 'Other'),
    ]

    student = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name='document_requests'
    )

    request_number = models.CharField(
        max_length=20,
        unique=True,
        null=True,
        blank=True
    )

    assigned_to = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='assigned_document_requests'
    )

    document_name = models.CharField(max_length=150)
    purpose = models.CharField(max_length=100, choices=PURPOSE_CHOICES)
    number_of_copies = models.PositiveIntegerField(default=1)
    preferred_date = models.DateField()
    remarks = models.TextField(blank=True)
    RELEASE_METHOD_CHOICES = [
        ('In-person Pickup', 'In-person Pickup'),
        ('Authorized Representative', 'Authorized Representative'),
        ('Courier', 'Courier'),
    ]

    release_date = models.DateTimeField(
        null=True,
        blank=True
    )

    released_to = models.CharField(
        max_length=150,
        blank=True
    )

    delivery_method = models.CharField(
        max_length=50,
        choices=RELEASE_METHOD_CHOICES,
        blank=True
    )
    status = models.CharField(
        max_length=20,
        choices=STATUS_CHOICES,
        default='Submitted'
    )

    date_requested = models.DateTimeField(auto_now_add=True)

    def save(self, *args, **kwargs):
        if not self.request_number:
            super().save(*args, **kwargs)
            self.request_number = f'REQ-{self.pk:06d}'
            super().save(update_fields=['request_number'])
        else:
            super().save(*args, **kwargs)

    def __str__(self):
        return f"{self.request_number} - {self.student.username} - {self.document_name}"

class DocumentRequestHistory(models.Model):

    document_request = models.ForeignKey(
        DocumentRequest,
        on_delete=models.CASCADE,
        related_name='history'
    )

    previous_status = models.CharField(
        max_length=30,
        blank=True
    )

    new_status = models.CharField(
        max_length=30,
        choices=DocumentRequest.STATUS_CHOICES
    )

    performed_by = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='document_request_actions'
    )

    remarks = models.TextField(blank=True)
    
    date_changed = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['date_changed']

    def __str__(self):
        return (
            f"{self.document_request.request_number}: "
            f"{self.previous_status} → {self.new_status}"
        )

class DocumentRequestAssignmentHistory(models.Model):

    document_request = models.ForeignKey(
        DocumentRequest,
        on_delete=models.CASCADE,
        related_name='assignment_history'
    )

    previous_assigned_to = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='previous_document_request_assignments'
    )

    assigned_to = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='document_request_assignments_received'
    )

    assigned_by = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='document_request_assignments_made'
    )

    date_assigned = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['date_assigned']

    def __str__(self):
        return (
            f"{self.document_request.request_number}: "
            f"Assigned to {self.assigned_to} "
            f"by {self.assigned_by}"
        )

class DocumentRequestAttachment(models.Model):

    document_request = models.ForeignKey(
        DocumentRequest,
        on_delete=models.CASCADE,
        related_name='attachments'
    )

    file = models.FileField(
        upload_to='document_attachments/'
    )

    uploaded_by = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='uploaded_document_attachments'
    )

    date_uploaded = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return (
            f"{self.document_request.request_number} - "
            f"{self.file.name}"
        )

class StudentNotification(models.Model):

    student = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name='notifications'
    )

    document_request = models.ForeignKey(
        DocumentRequest,
        on_delete=models.CASCADE,
        related_name='notifications'
    )

    title = models.CharField(max_length=150)

    message = models.TextField()

    is_read = models.BooleanField(default=False)

    date_created = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-date_created']

    def __str__(self):
        return f"{self.student.username} - {self.title}"
