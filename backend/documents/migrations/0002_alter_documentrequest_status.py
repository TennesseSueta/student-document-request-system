
from django.db import migrations, models


def update_old_statuses(apps, schema_editor):
    DocumentRequest = apps.get_model('documents', 'DocumentRequest')

    status_mapping = {
        'Pending': 'Submitted',
        'Processing': 'For Processing',
        'Approved': 'Ready for Release',
        'Completed': 'Released',
    }

    for old_status, new_status in status_mapping.items():
        DocumentRequest.objects.filter(
            status=old_status
        ).update(status=new_status)


def reverse_old_statuses(apps, schema_editor):
    DocumentRequest = apps.get_model('documents', 'DocumentRequest')

    reverse_mapping = {
        'Submitted': 'Pending',
        'For Processing': 'Processing',
        'Ready for Release': 'Approved',
        'Released': 'Completed',
    }

    for new_status, old_status in reverse_mapping.items():
        DocumentRequest.objects.filter(
            status=new_status
        ).update(status=old_status)


class Migration(migrations.Migration):

    dependencies = [
        ('documents', '0001_initial'),
    ]

    operations = [
        migrations.RunPython(
            update_old_statuses,
            reverse_old_statuses,
        ),
        migrations.AlterField(
            model_name='documentrequest',
            name='status',
            field=models.CharField(
                choices=[
                    ('Submitted', 'Submitted'),
                    ('Under Verification', 'Under Verification'),
                    ('For Processing', 'For Processing'),
                    ('Ready for Release', 'Ready for Release'),
                    ('Released', 'Released'),
                    ('Rejected', 'Rejected'),
                ],
                default='Submitted',
                max_length=20,
            ),
        ),
    ]
