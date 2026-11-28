
from datetime import date, timedelta

from django.db import transaction
from django.utils import timezone
from django.contrib.auth.models import User

from documents.models import (
    DocumentRequest,
    DocumentRequestHistory,
    DocumentRequestAssignmentHistory,
    StudentNotification,
)


USERNAMES = [
    'anna', 'bea', 'carlo', 'david', 'ella',
    'frank', 'grace', 'henry', 'iris', 'joshua',
    'kevin', 'lia', 'marco', 'nina', 'oliver',
    'paula', 'quinn', 'rafael', 'sophia', 'theo',
    'ursula', 'victor', 'wendy', 'xavier', 'yvonne'
]

DOCUMENTS = [
    'Transcript of Records (TOR)',
    'Certificate of Enrollment',
    'Certificate of Good Moral',
    'Diploma',
    'Certificate of Grades',
    'Certificate of Graduation',
]

PURPOSES = [
    'Employment',
    'Scholarship Application',
    'School Requirement',
    'Transfer to Another School',
    'Personal Use',
    'Other',
]

STATUSES = (
    ['Submitted'] * 5
    + ['Under Verification'] * 4
    + ['For Processing'] * 4
    + ['Ready for Release'] * 4
    + ['Released'] * 4
    + ['Rejected'] * 4
)


def create_demo_requests():
    if User.objects.filter(username__in=USERNAMES).count() != 25:
        raise Exception('Expected all 25 demo student accounts.')

    if DocumentRequest.objects.filter(
        student__username__in=USERNAMES
    ).exists():
        raise Exception('Demo requests already exist. Nothing created.')

    admin = User.objects.get(username='admin')
    records = User.objects.get(username='records_personnel')

    with transaction.atomic():

        for i, username in enumerate(USERNAMES):
            student = User.objects.get(username=username)
            status = STATUSES[i]

            remarks = 'DEMO DATA - Created for system demonstration.'

            if status == 'Rejected':
                remarks = (
                    'DEMO DATA - Request does not meet the stated '
                    'document requirements.'
                )

            request = DocumentRequest(
                student=student,
                document_name=DOCUMENTS[i % len(DOCUMENTS)],
                purpose=PURPOSES[i % len(PURPOSES)],
                number_of_copies=(i % 3) + 1,
                preferred_date=date.today() + timedelta(days=7),
                status=status,
                remarks=remarks,
            )

            if status in [
                'For Processing',
                'Ready for Release',
                'Released'
            ]:
                request.assigned_to = records

            if status == 'Released':
                request.release_date = timezone.now()
                request.released_to = student.get_full_name()
                request.delivery_method = 'In-person Pickup'

            request.save()

            if status != 'Submitted':
                performer = (
                    records
                    if status in [
                        'For Processing',
                        'Ready for Release',
                        'Released'
                    ]
                    else admin
                )

                DocumentRequestHistory.objects.create(
                    document_request=request,
                    previous_status='Submitted',
                    new_status=status,
                    performed_by=performer,
                    remarks=remarks,
                )

            if request.assigned_to:
                DocumentRequestAssignmentHistory.objects.create(
                    document_request=request,
                    previous_assigned_to=None,
                    assigned_to=records,
                    assigned_by=admin,
                )

            StudentNotification.objects.create(
                student=student,
                document_request=request,
                title=f'Request {status}',
                message=(
                    f'Your demo request {request.request_number} for '
                    f'{request.document_name} has status: {status}.'
                ),
                is_read=False,
            )

    print('SUCCESS: 25 demo requests created.')
    print('DEMO REQUESTS:', DocumentRequest.objects.filter(
        student__username__in=USERNAMES
    ).count())


create_demo_requests()
