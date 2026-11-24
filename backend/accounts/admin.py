from django.contrib import admin
from .models import StudentProfile


@admin.register(StudentProfile)
class StudentProfileAdmin(admin.ModelAdmin):
    list_display = ('student_id', 'user', 'course', 'year_level')
    search_fields = (
        'student_id',
        'user__first_name',
        'user__last_name',
        'user__username',
    )