using AutoMapper;
using RoleBasedAuth.Application.DTOs.Role;
using RoleBasedAuth.Application.DTOs.User;
using RoleBasedAuth.Domain.Entities;

namespace RoleBasedAuth.Application.Mappings
{
    public class MappingProfile : Profile
    {
        public MappingProfile()
        {
            CreateMap<AppUser, UserDto>();
            CreateMap<AppRole, RoleDto>();
        }
    }
}
