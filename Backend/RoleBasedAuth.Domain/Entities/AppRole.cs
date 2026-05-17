using Microsoft.AspNetCore.Identity;

namespace RoleBasedAuth.Domain.Entities
{
    public class AppRole : IdentityRole
    {
        public string Description { get; set; }
    }
}
