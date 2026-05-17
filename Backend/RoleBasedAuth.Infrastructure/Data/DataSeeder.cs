using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.DependencyInjection;
using RoleBasedAuth.Domain.Entities;
using System;
using System.Threading.Tasks;

namespace RoleBasedAuth.Infrastructure.Data
{
    public static class DataSeeder
    {
        public static async Task SeedRolesAndAdminAsync(IServiceProvider serviceProvider)
        {
            var roleManager = serviceProvider.GetRequiredService<RoleManager<AppRole>>();
            var userManager = serviceProvider.GetRequiredService<UserManager<AppUser>>();

            string[] roleNames = { "Quản trị viên", "Quản lý", "Người dùng" };

            foreach (var roleName in roleNames)
            {
                var roleExist = await roleManager.RoleExistsAsync(roleName);
                if (!roleExist)
                {
                    await roleManager.CreateAsync(new AppRole { Name = roleName, Description = $"Vai trò {roleName}" });
                }
            }

            var adminUser = new AppUser
            {
                UserName = "admin@admin.com",
                Email = "admin@admin.com",
                FullName = "Quản trị viên hệ thống",
                EmailConfirmed = true,
                IsActive = true
            };

            var user = await userManager.FindByEmailAsync(adminUser.Email);
            if (user == null)
            {
                var createPowerUser = await userManager.CreateAsync(adminUser, "Admin@123");
                if (createPowerUser.Succeeded)
                {
                    await userManager.AddToRoleAsync(adminUser, "Quản trị viên");
                }
            }
        }
    }
}
