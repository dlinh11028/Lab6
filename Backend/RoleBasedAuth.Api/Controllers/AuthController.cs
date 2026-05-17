using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using RoleBasedAuth.Application.DTOs.Auth;
using RoleBasedAuth.Application.Interfaces;
using RoleBasedAuth.Application.Wrappers;
using RoleBasedAuth.Domain.Entities;
using System.Threading.Tasks;
using System;
using System.Linq;

namespace RoleBasedAuth.Api.Controllers
{
    [Route("api/auth")]
    [ApiController]
    public class AuthController : ControllerBase
    {
        private readonly UserManager<AppUser> _userManager;
        private readonly SignInManager<AppUser> _signInManager;
        private readonly ITokenService _tokenService;

        public AuthController(UserManager<AppUser> userManager, SignInManager<AppUser> signInManager, ITokenService tokenService)
        {
            _userManager = userManager;
            _signInManager = signInManager;
            _tokenService = tokenService;
        }

        [HttpPost("dang-ky")]
        public async Task<IActionResult> Register([FromBody] RegisterRequest request)
        {
            var userExists = await _userManager.FindByEmailAsync(request.Email);
            if (userExists != null)
                return BadRequest(new ApiResponse<string>("Email đã được sử dụng"));

            AppUser user = new()
            {
                Email = request.Email,
                SecurityStamp = Guid.NewGuid().ToString(),
                UserName = request.Email,
                FullName = request.FullName,
                IsActive = true
            };

            var result = await _userManager.CreateAsync(user, request.Password);
            if (!result.Succeeded)
            {
                var errors = result.Errors.Select(e => e.Description).ToList();
                var response = new ApiResponse<string>("Đăng ký thất bại");
                response.Errors = errors;
                return BadRequest(response);
            }

            // Gán role mặc định là Người dùng
            await _userManager.AddToRoleAsync(user, "Người dùng");

            return Ok(new ApiResponse<string>(null, "Đăng ký thành công"));
        }

        [HttpPost("dang-nhap")]
        public async Task<IActionResult> Login([FromBody] LoginRequest request)
        {
            var user = await _userManager.FindByEmailAsync(request.Email);
            if (user == null)
                return Unauthorized(new ApiResponse<string>("Thông tin đăng nhập không chính xác"));

            if (!user.IsActive)
                return Unauthorized(new ApiResponse<string>("Tài khoản của bạn đã bị vô hiệu hóa"));

            var result = await _signInManager.CheckPasswordSignInAsync(user, request.Password, false);
            if (!result.Succeeded)
                return Unauthorized(new ApiResponse<string>("Thông tin đăng nhập không chính xác"));

            var tokenResponse = await _tokenService.GenerateTokenAsync(user);
            return Ok(new ApiResponse<TokenResponse>(tokenResponse, "Đăng nhập thành công"));
        }

        [HttpPost("lam-moi-token")]
        public async Task<IActionResult> RefreshToken([FromBody] RefreshTokenRequest request)
        {
            var result = await _tokenService.RefreshTokenAsync(request);
            return Ok(new ApiResponse<TokenResponse>(result, "Làm mới token thành công"));
        }

        [HttpPost("dang-xuat")]
        public async Task<IActionResult> Logout()
        {
            // Trong JWT, đăng xuất thường là xóa token ở client.
            // Có thể mở rộng bằng cách lưu Refresh Token bị thu hồi vào Database.
            await _signInManager.SignOutAsync();
            return Ok(new ApiResponse<string>(null, "Đăng xuất thành công"));
        }
    }
}
