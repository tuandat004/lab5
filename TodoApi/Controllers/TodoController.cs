using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TodoApi.DTOs;
using TodoApi.Services;

namespace TodoApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class TodoController : ControllerBase
{
    private readonly TodoService _todoService;

    public TodoController(TodoService todoService)
    {
        _todoService = todoService;
    }

    private int GetUserId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    /// <summary>GET api/todo — Lấy tất cả todo của user đang đăng nhập</summary>
    [HttpGet]
    public async Task<IActionResult> GetTodos()
    {
        var todos = await _todoService.GetUserTodosAsync(GetUserId());
        return Ok(new ApiResponse<List<TodoResponse>>(true, todos, null));
    }

    /// <summary>POST api/todo — Tạo todo mới</summary>
    [HttpPost]
    public async Task<IActionResult> CreateTodo([FromBody] CreateTodoRequest req)
    {
        if (string.IsNullOrWhiteSpace(req.Title))
            return BadRequest(new ApiResponse<object>(false, null, "Tiêu đề không được trống."));

        var todo = await _todoService.CreateTodoAsync(GetUserId(), req);
        return CreatedAtAction(nameof(GetTodos), new ApiResponse<TodoResponse>(true, todo, "Tạo todo thành công!"));
    }

    /// <summary>PUT api/todo/{id} — Cập nhật todo</summary>
    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateTodo(int id, [FromBody] UpdateTodoRequest req)
    {
        var todo = await _todoService.UpdateTodoAsync(GetUserId(), id, req);
        if (todo is null)
            return NotFound(new ApiResponse<object>(false, null, "Không tìm thấy todo."));
        return Ok(new ApiResponse<TodoResponse>(true, todo, "Cập nhật thành công!"));
    }

    /// <summary>DELETE api/todo/{id} — Xóa todo</summary>
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteTodo(int id)
    {
        var deleted = await _todoService.DeleteTodoAsync(GetUserId(), id);
        if (!deleted)
            return NotFound(new ApiResponse<object>(false, null, "Không tìm thấy todo."));
        return Ok(new ApiResponse<object>(true, null, "Xóa thành công!"));
    }
}
