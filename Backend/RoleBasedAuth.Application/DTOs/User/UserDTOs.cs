using System.Collections.Generic;

namespace RoleBasedAuth.Application.DTOs.User
{
    public class UserDto
    {
        public string Id { get; set; }
        public string Email { get; set; }
        public string FullName { get; set; }
        public bool IsActive { get; set; }
        public IList<string> Roles { get; set; }
    }

    public class UpdateUserDto
    {
        public string FullName { get; set; }
    }
    
    public class ChangePasswordDto
    {
        public string CurrentPassword { get; set; }
        public string NewPassword { get; set; }
    }
}
