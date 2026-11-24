
from django.db import models
from django.contrib.auth.models import User


class StudentProfile(models.Model):
    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        related_name='student_profile'
    )
    student_id = models.CharField(max_length=30, unique=True)
    course = models.CharField(max_length=100)
    year_level = models.CharField(max_length=30)

    def __str__(self):
        return f"{self.student_id} - {self.user.get_full_name()}"
