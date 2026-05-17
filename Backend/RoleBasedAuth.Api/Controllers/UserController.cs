using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RoleBasedAuth.Application.DTOs.User;
using RoleBasedAuth.Application.Wrappers;
using RoleBasedAuth.Domain.Entities;
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;

namespace RoleBasedAuth.Api.Controllers
{
    [Route("api/nguoi-dung")]
    [ApiController]
    [Authorize]
    public class UserController : ControllerBase
    {
        private readonly UserManager<AppUser> _userManager;

        public UserController(UserManager<AppUser> userManager)
        {
            _userManager = userManager;
        }

        [HttpGet]
        [Authorize(Roles = "Quản trị viên")]
        public async Task<IActionResult> GetUsers()
        {
            var users = await _userManager.Users.ToListAsync();
            var userDtos = new List<UserDto>();

            foreach (var user in users)
            {
                var roles = await _userManager.GetRolesAsync(user);
                userDtos.Add(new UserDto
                {
                    Id = user.Id,
                    Email = user.Email,
                    FullName = user.FullName,
                    IsActive = user.IsActive,
                    Roles = roles
                });
            }

            return Ok(new ApiResponse<IEnumerable<UserDto>>(userDtos, "Lấy danh sách người dùng thành công"));
        }

        [HttpGet("{id}")]
        [Authorize(Roles = "Quản trị viên")]
        public async Task<IActionResult> GetUserById(string id)
        {
            var user = await _userManager.FindByIdAsync(id);
            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            var roles = await _userManager.GetRolesAsync(user);
            var userDto = new UserDto
            {
                Id = user.Id,
                Email = user.Email,
                FullName = user.FullName,
                IsActive = user.IsActive,
                Roles = roles
            };

            return Ok(new ApiResponse<UserDto>(userDto, "Lấy thông tin người dùng thành công"));
        }

        [HttpGet("toi")]
        public async Task<IActionResult> GetMyProfile()
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            var user = await _userManager.FindByIdAsync(userId);
            
            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            var roles = await _userManager.GetRolesAsync(user);
            var userDto = new UserDto
            {
                Id = user.Id,
                Email = user.Email,
                FullName = user.FullName,
                IsActive = user.IsActive,
                Roles = roles
            };

            return Ok(new ApiResponse<UserDto>(userDto, "Lấy thông tin cá nhân thành công"));
        }

        [HttpPut("toi")]
        public async Task<IActionResult> UpdateMyProfile([FromBody] UpdateUserDto request)
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            var user = await _userManager.FindByIdAsync(userId);

            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            user.FullName = request.FullName;
            await _userManager.UpdateAsync(user);

            return Ok(new ApiResponse<string>(null, "Cập nhật thông tin thành công"));
        }
        
        [HttpPut("toi/doi-mat-khau")]
        public async Task<IActionResult> ChangePassword([FromBody] ChangePasswordDto request)
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            var user = await _userManager.FindByIdAsync(userId);

            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            var result = await _userManager.ChangePasswordAsync(user, request.CurrentPassword, request.NewPassword);
            
            if (!result.Succeeded)
            {
                return BadRequest(new ApiResponse<string>("Mật khẩu hiện tại không đúng hoặc mật khẩu mới không hợp lệ"));
            }

            return Ok(new ApiResponse<string>(null, "Đổi mật khẩu thành công"));
        }

        [HttpPut("{id}/trang-thai")]
        [Authorize(Roles = "Quản trị viên")]
        public async Task<IActionResult> ToggleUserStatus(string id)
        {
            var user = await _userManager.FindByIdAsync(id);
            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            user.IsActive = !user.IsActive;
            await _userManager.UpdateAsync(user);

            var status = user.IsActive ? "kích hoạt" : "vô hiệu hóa";
            return Ok(new ApiResponse<string>(null, $"Đã {status} người dùng"));
        }

        [HttpDelete("{id}")]
        [Authorize(Roles = "Quản trị viên")]
        public async Task<IActionResult> DeleteUser(string id)
        {
            var user = await _userManager.FindByIdAsync(id);
            if (user == null)
                return NotFound(new ApiResponse<string>("Không tìm thấy người dùng"));

            var currentUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (user.Id == currentUserId)
            {
                return BadRequest(new ApiResponse<string>("Không thể xóa chính mình"));
            }

            await _userManager.DeleteAsync(user);
            return Ok(new ApiResponse<string>(null, "Xóa người dùng thành công"));
        }
    }
}
