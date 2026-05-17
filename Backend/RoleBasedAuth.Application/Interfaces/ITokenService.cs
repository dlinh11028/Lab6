using RoleBasedAuth.Application.DTOs.Auth;
using RoleBasedAuth.Domain.Entities;
using System.Threading.Tasks;

namespace RoleBasedAuth.Application.Interfaces
{
    public interface ITokenService
    {
        Task<TokenResponse> GenerateTokenAsync(AppUser user);
        Task<TokenResponse> RefreshTokenAsync(RefreshTokenRequest request);
    }
}
