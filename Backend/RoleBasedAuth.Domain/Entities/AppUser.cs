using Microsoft.AspNetCore.Identity;

namespace RoleBasedAuth.Domain.Entities
{
    public class AppUser : IdentityUser
    {
        public string FullName { get; set; }
        public bool IsActive { get; set; } = true;
    }
}
