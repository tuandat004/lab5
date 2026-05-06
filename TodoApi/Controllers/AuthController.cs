using Microsoft.AspNetCore.Mvc;
using TodoApi.DTOs;
using TodoApi.Services;

namespace TodoApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly AuthService _authService;

    public AuthController(AuthService authService)
    {
        _authService = authService;
    }

    /// <summary>POST api/auth/register — Đăng ký tài khoản mới</summary>
    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterRequest req)
    {
        if (string.IsNullOrWhiteSpace(req.Email) || string.IsNullOrWhiteSpace(req.Password))
            return BadRequest(new AuthResponse(false, null, "Email và mật khẩu không được trống."));

        var result = await _authService.RegisterAsync(req);
        return result.Status ? Ok(result) : BadRequest(result);
    }

    /// <summary>POST api/auth/login — Đăng nhập và nhận JWT token</summary>
    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginRequest req)
    {
        if (string.IsNullOrWhiteSpace(req.Email) || string.IsNullOrWhiteSpace(req.Password))
            return BadRequest(new AuthResponse(false, null, "Email và mật khẩu không được trống."));

        var result = await _authService.LoginAsync(req);
        return result.Status ? Ok(result) : Unauthorized(result);
    }
}
