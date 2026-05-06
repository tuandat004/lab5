namespace TodoApi.DTOs;

public record RegisterRequest(string Email, string Password);
public record LoginRequest(string Email, string Password);
public record AuthResponse(bool Status, string? Token, string? Message);

public record CreateTodoRequest(string Title, string Description);
public record UpdateTodoRequest(string Title, string Description, bool IsCompleted);

public record TodoResponse(
    int Id,
    string Title,
    string Description,
    bool IsCompleted,
    DateTime CreatedAt
);

public record ApiResponse<T>(bool Status, T? Data, string? Message);
