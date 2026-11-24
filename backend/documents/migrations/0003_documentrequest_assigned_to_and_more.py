
import django.db.models.deletion
from django.conf import settings
from django.db import migrations, models


def populate_request_numbers(apps, schema_editor):
    DocumentRequest = apps.get_model('documents', 'DocumentRequest')

    requests = DocumentRequest.objects.filter(
        request_number__isnull=True
    ).order_by('id')

    for request in requests:
        request.request_number = f'REQ-{request.id:06d}'
        request.save(update_fields=['request_number'])


class Migration(migrations.Migration):

    dependencies = [
        ('documents', '0002_alter_documentrequest_status'),
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.AddField(
            model_name='documentrequest',
            name='assigned_to',
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.SET_NULL,
                related_name='assigned_document_requests',
                to=settings.AUTH_USER_MODEL,
            ),
        ),
        migrations.AddField(
            model_name='documentrequest',
            name='request_number',
            field=models.CharField(
                blank=True,
                max_length=20,
                null=True,
                unique=True,
            ),
        ),
        migrations.RunPython(
            populate_request_numbers,
            migrations.RunPython.noop,
        ),
    ]
