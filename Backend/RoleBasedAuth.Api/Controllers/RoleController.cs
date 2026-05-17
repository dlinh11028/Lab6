using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RoleBasedAuth.Application.DTOs.Role;
using RoleBasedAuth.Application.Wrappers;
using RoleBasedAuth.Domain.Entities;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RoleBasedAuth.Api.Controllers
{
    [Route("api/vai-tro")]
    [ApiController]
    [Authorize(Roles = "Quản trị viên")]
    public class RoleController : ControllerBase
    {
        private readonly RoleManager<AppRole> _roleManager;
        private readonly UserManager<AppUser> _userManager;

        public RoleController(RoleManager<AppRole> roleManager, UserManager<AppUser> userManager)
        {
            _roleManager = roleManager;
            _userManager = userManager;
        }

        [HttpGet]
        public async Task<IActionResult> GetRoles()
        {
            var roles = await _roleManager.Roles.ToListAsync();
            var roleDtos = roles.Select(r => new RoleDto
            {
                Id = r.Id,
                Name = r.Name,
                Description = r.Description
            }).ToList();

            return Ok(new ApiResponse<IEnumerable<RoleDto>>(roleDtos, "Lấy danh sách vai trò thành công"));
        }

        [HttpPost("~/api/nguoi-dung/{userId}/vai-tro")]
        public async Task<IActionResult> AddRoleToUser(string userId, [FromBody] UserRoleDto request)
        {
            var user = await _userManager.FindByIdAsync(userId);
            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            var roleExists = await _roleManager.RoleExistsAsync(request.RoleName);
            if (!roleExists)
                return NotFound(new ApiResponse<string>("Vai trò không tồn tại"));

            var isInRole = await _userManager.IsInRoleAsync(user, request.RoleName);
            if (isInRole)
                return BadRequest(new ApiResponse<string>("Người dùng đã có vai trò này"));

            await _userManager.AddToRoleAsync(user, request.RoleName);
            return Ok(new ApiResponse<string>(null, "Gán vai trò thành công"));
        }

        [HttpDelete("~/api/nguoi-dung/{userId}/vai-tro")]
        public async Task<IActionResult> RemoveRoleFromUser(string userId, [FromBody] UserRoleDto request)
        {
            var user = await _userManager.FindByIdAsync(userId);
            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            var isInRole = await _userManager.IsInRoleAsync(user, request.RoleName);
            if (!isInRole)
                return BadRequest(new ApiResponse<string>("Người dùng không có vai trò này"));

            await _userManager.RemoveFromRoleAsync(user, request.RoleName);
            return Ok(new ApiResponse<string>(null, "Xóa vai trò thành công"));
        }
    }
}
