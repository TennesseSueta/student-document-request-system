
from datetime import date

from django.contrib.auth.models import User, Group
from django.test import TestCase

from rest_framework.test import APIClient

from .models import (
    DocumentRequest,
    DocumentRequestHistory,
    DocumentRequestAssignmentHistory,
    StudentNotification,
)


class DocumentRequestModelTests(TestCase):

    def setUp(self):
        self.student = User.objects.create_user(
            username='test_student',
            password='testpass123'
        )

    def test_request_number_is_generated(self):
        request = DocumentRequest.objects.create(
            student=self.student,
            document_name='Diploma',
            purpose='Employment',
            number_of_copies=1,
            preferred_date=date(2026, 12, 1),
        )

        self.assertEqual(
            request.request_number,
            f'REQ-{request.pk:06d}'
        )

    def test_request_default_status_is_submitted(self):
        request = DocumentRequest.objects.create(
            student=self.student,
            document_name='Transcript of Records',
            purpose='Scholarship Application',
            number_of_copies=1,
            preferred_date=date(2026, 12, 1),
        )

        self.assertEqual(request.status, 'Submitted')


class DocumentRequestHistoryTests(TestCase):

    def setUp(self):
        self.student = User.objects.create_user(
            username='history_student',
            password='testpass123'
        )

        self.staff = User.objects.create_user(
            username='history_staff',
            password='testpass123'
        )

        self.request = DocumentRequest.objects.create(
            student=self.student,
            document_name='Diploma',
            purpose='Employment',
            number_of_copies=1,
            preferred_date=date(2026, 12, 1),
        )

    def test_status_history_is_saved(self):
        history = DocumentRequestHistory.objects.create(
            document_request=self.request,
            previous_status='Submitted',
            new_status='Under Verification',
            performed_by=self.staff,
            remarks='Documents received.'
        )

        self.assertEqual(
            history.previous_status,
            'Submitted'
        )
        self.assertEqual(
            history.new_status,
            'Under Verification'
        )
        self.assertEqual(history.performed_by, self.staff)

    def test_assignment_history_is_saved(self):
        history = DocumentRequestAssignmentHistory.objects.create(
            document_request=self.request,
            assigned_to=self.staff,
            assigned_by=self.staff,
        )

        self.assertEqual(history.assigned_to, self.staff)
        self.assertEqual(history.assigned_by, self.staff)


class StudentNotificationTests(TestCase):

    def setUp(self):
        self.student = User.objects.create_user(
            username='notification_student',
            password='testpass123'
        )

        self.request = DocumentRequest.objects.create(
            student=self.student,
            document_name='Certificate of Enrollment',
            purpose='School Requirement',
            number_of_copies=1,
            preferred_date=date(2026, 12, 1),
        )

    def test_notification_is_created_as_unread(self):
        notification = StudentNotification.objects.create(
            student=self.student,
            document_request=self.request,
            title='Request Submitted',
            message='Your request has been received.'
        )

        self.assertFalse(notification.is_read)

    def test_notification_can_be_marked_as_read(self):
        notification = StudentNotification.objects.create(
            student=self.student,
            document_request=self.request,
            title='Request Submitted',
            message='Your request has been received.'
        )

        notification.is_read = True
        notification.save()

        notification.refresh_from_db()

        self.assertTrue(notification.is_read)


class RolePermissionTests(TestCase):

    def setUp(self):
        self.client = APIClient()

        self.student = User.objects.create_user(
            username='api_student',
            password='testpass123'
        )

        self.staff = User.objects.create_user(
            username='api_staff',
            password='testpass123'
        )

        self.admin = User.objects.create_superuser(
            username='api_admin',
            email='admin@test.com',
            password='testpass123'
        )

        student_group, _ = Group.objects.get_or_create(
            name='Student'
        )

        staff_group, _ = Group.objects.get_or_create(
            name='Records Personnel'
        )

        self.student.groups.add(student_group)
        self.staff.groups.add(staff_group)

    def test_student_cannot_assign_requests(self):
        self.client.force_authenticate(user=self.student)

        response = self.client.patch(
            '/api/documents/staff/999999/assign/',
            {},
            format='json'
        )

        self.assertEqual(response.status_code, 403)

    def test_staff_cannot_assign_requests(self):
        self.client.force_authenticate(user=self.staff)

        response = self.client.patch(
            '/api/documents/staff/999999/assign/',
            {},
            format='json'
        )

        self.assertEqual(response.status_code, 403)

    def test_admin_can_access_assignment_endpoint(self):
        self.client.force_authenticate(user=self.admin)

        response = self.client.patch(
            '/api/documents/staff/999999/assign/',
            {},
            format='json'
        )

        self.assertEqual(response.status_code, 404)

    def test_student_cannot_access_status_update(self):
        self.client.force_authenticate(user=self.student)

        response = self.client.patch(
           '/api/documents/staff/999999/update-status/',
            {},
            format='json'
        )

        self.assertEqual(response.status_code, 403)

    def test_staff_can_access_status_update(self):
        self.client.force_authenticate(user=self.staff)

        response = self.client.patch(
            '/api/documents/staff/999999/update-status/',
            {},
            format='json'
        )

        self.assertEqual(response.status_code, 404)

    def test_admin_can_access_status_update(self):
        self.client.force_authenticate(user=self.admin)

        response = self.client.patch(
            '/api/documents/staff/999999/update-status/',
            {},
            format='json'
        )

        self.assertEqual(response.status_code, 404)
