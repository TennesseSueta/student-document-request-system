from rest_framework.permissions import BasePermission


class IsStudent(BasePermission):
    def has_permission(self, request, view):
        return (
            request.user.is_authenticated
            and request.user.groups.filter(name='Student').exists()
        )


class IsRecordsPersonnel(BasePermission):
    def has_permission(self, request, view):
        return (
            request.user.is_authenticated
            and (
                request.user.is_superuser
                or request.user.groups.filter(
                    name='Records Personnel'
                ).exists()
            )
        )


class IsAdministrator(BasePermission):
    def has_permission(self, request, view):
        return (
            request.user.is_authenticated
            and (
                request.user.is_superuser
                or request.user.groups.filter(
                    name='Administrator'
                ).exists()
            )
        )


class IsRecordsPersonnelOrAdministrator(BasePermission):
    def has_permission(self, request, view):
        user = request.user

        return (
            user.is_authenticated
            and (
                user.is_superuser
                or user.groups.filter(
                    name__in=['Records Personnel', 'Administrator']
                ).exists()
            )
        )