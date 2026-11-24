
from django.contrib.auth.models import User, Group
from rest_framework import serializers
from .models import StudentProfile


class RegistrationSerializer(serializers.ModelSerializer):
    student_id = serializers.CharField(write_only=True)
    course = serializers.CharField(write_only=True)
    year_level = serializers.CharField(write_only=True)
    password = serializers.CharField(write_only=True, min_length=8)

    class Meta:
        model = User
        fields = [
            'first_name',
            'last_name',
            'email',
            'student_id',
            'course',
            'year_level',
            'password',
        ]

    def validate_student_id(self, value):
        if User.objects.filter(username=value).exists():
            raise serializers.ValidationError(
                'This Student ID is already registered.'
            )

        if StudentProfile.objects.filter(student_id=value).exists():
            raise serializers.ValidationError(
                'This Student ID is already registered.'
            )

        return value

    def create(self, validated_data):
        student_id = validated_data.pop('student_id')
        course = validated_data.pop('course')
        year_level = validated_data.pop('year_level')
        password = validated_data.pop('password')

        user = User.objects.create_user(
            username=student_id,
            password=password,
            **validated_data
        )

        StudentProfile.objects.create(
            user=user,
            student_id=student_id,
            course=course,
            year_level=year_level,
        )

        student_group, created = Group.objects.get_or_create(
            name='Student'
        )

        user.groups.add(student_group)

        return user
