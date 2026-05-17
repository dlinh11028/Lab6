namespace RoleBasedAuth.Application.DTOs.Role
{
    public class RoleDto
    {
        public string Id { get; set; }
        public string Name { get; set; }
        public string Description { get; set; }
    }

    public class UserRoleDto
    {
        public string RoleName { get; set; }
    }
}
