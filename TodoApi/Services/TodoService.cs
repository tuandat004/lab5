using Microsoft.EntityFrameworkCore;
using TodoApi.Data;
using TodoApi.DTOs;
using TodoApi.Models;

namespace TodoApi.Services;

public class TodoService
{
    private readonly AppDbContext _db;

    public TodoService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<List<TodoResponse>> GetUserTodosAsync(int userId)
    {
        return await _db.Todos
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.CreatedAt)
            .Select(t => new TodoResponse(t.Id, t.Title, t.Description, t.IsCompleted, t.CreatedAt))
            .ToListAsync();
    }

    public async Task<TodoResponse?> CreateTodoAsync(int userId, CreateTodoRequest req)
    {
        var todo = new TodoItem
        {
            UserId = userId,
            Title = req.Title,
            Description = req.Description
        };
        _db.Todos.Add(todo);
        await _db.SaveChangesAsync();
        return new TodoResponse(todo.Id, todo.Title, todo.Description, todo.IsCompleted, todo.CreatedAt);
    }

    public async Task<TodoResponse?> UpdateTodoAsync(int userId, int todoId, UpdateTodoRequest req)
    {
        var todo = await _db.Todos.FirstOrDefaultAsync(t => t.Id == todoId && t.UserId == userId);
        if (todo is null) return null;

        todo.Title = req.Title;
        todo.Description = req.Description;
        todo.IsCompleted = req.IsCompleted;
        await _db.SaveChangesAsync();
        return new TodoResponse(todo.Id, todo.Title, todo.Description, todo.IsCompleted, todo.CreatedAt);
    }

    public async Task<bool> DeleteTodoAsync(int userId, int todoId)
    {
        var todo = await _db.Todos.FirstOrDefaultAsync(t => t.Id == todoId && t.UserId == userId);
        if (todo is null) return false;

        _db.Todos.Remove(todo);
        await _db.SaveChangesAsync();
        return true;
    }
}
