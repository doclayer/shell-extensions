using System;
using System.Collections.Generic;
using System.IO;
using Microsoft.Data.Sqlite;

namespace Doclayer.ShellExtension;

/// <summary>
/// Client for reading local Doclayer status from SQLite database.
/// Used by shell extension for icon overlays and menu state.
/// </summary>
public class DoclayerLocalClient : IDisposable
{
    private readonly string _dbPath;
    private SqliteConnection? _connection;

    public DoclayerLocalClient()
    {
        var appData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        var doclayerDir = Path.Combine(appData, "Doclayer");
        Directory.CreateDirectory(doclayerDir);
        _dbPath = Path.Combine(doclayerDir, "status.db");
    }

    private SqliteConnection GetConnection()
    {
        if (_connection == null)
        {
            _connection = new SqliteConnection($"Data Source={_dbPath}");
            _connection.Open();
        }
        return _connection;
    }

    /// <summary>
    /// Get processing status for a file.
    /// </summary>
    public ProcessingStatus GetFileStatus(string filePath)
    {
        try
        {
            if (!File.Exists(_dbPath))
                return ProcessingStatus.Unknown;

            using var cmd = GetConnection().CreateCommand();
            cmd.CommandText = "SELECT status FROM document_status WHERE file_path = @path";
            cmd.Parameters.AddWithValue("@path", Path.GetFullPath(filePath));
            
            var result = cmd.ExecuteScalar();
            if (result == null)
                return ProcessingStatus.Unknown;

            return result.ToString() switch
            {
                "pending" => ProcessingStatus.Pending,
                "processing" => ProcessingStatus.Processing,
                "completed" => ProcessingStatus.Completed,
                "failed" => ProcessingStatus.Failed,
                _ => ProcessingStatus.Unknown
            };
        }
        catch
        {
            return ProcessingStatus.Unknown;
        }
    }

    /// <summary>
    /// Check if user is authenticated.
    /// </summary>
    public bool IsAuthenticated()
    {
        try
        {
            if (!File.Exists(_dbPath))
                return false;

            using var cmd = GetConnection().CreateCommand();
            cmd.CommandText = "SELECT value FROM auth_state WHERE key IN ('token', 'api_key') LIMIT 1";
            
            var result = cmd.ExecuteScalar();
            return result != null && !string.IsNullOrEmpty(result.ToString());
        }
        catch
        {
            return false;
        }
    }

    /// <summary>
    /// Get authenticated user email.
    /// </summary>
    public string? GetUserEmail()
    {
        try
        {
            if (!File.Exists(_dbPath))
                return null;

            using var cmd = GetConnection().CreateCommand();
            cmd.CommandText = "SELECT value FROM auth_state WHERE key = 'user_email'";
            
            var result = cmd.ExecuteScalar();
            return result?.ToString();
        }
        catch
        {
            return null;
        }
    }

    /// <summary>
    /// Set file processing status.
    /// </summary>
    public void SetFileStatus(string filePath, ProcessingStatus status, string? jobId = null)
    {
        try
        {
            EnsureTableExists();

            using var cmd = GetConnection().CreateCommand();
            cmd.CommandText = @"
                INSERT OR REPLACE INTO document_status 
                    (file_path, status, job_id, updated_at)
                VALUES (@path, @status, @jobId, @updated)";
            cmd.Parameters.AddWithValue("@path", Path.GetFullPath(filePath));
            cmd.Parameters.AddWithValue("@status", status.ToString().ToLower());
            cmd.Parameters.AddWithValue("@jobId", jobId ?? (object)DBNull.Value);
            cmd.Parameters.AddWithValue("@updated", DateTime.UtcNow.ToString("o"));
            cmd.ExecuteNonQuery();
        }
        catch
        {
            // Ignore errors - status is non-critical
        }
    }

    /// <summary>
    /// Set authentication state.
    /// </summary>
    public void SetAuthState(string key, string value)
    {
        try
        {
            EnsureTableExists();

            using var cmd = GetConnection().CreateCommand();
            cmd.CommandText = @"
                INSERT OR REPLACE INTO auth_state (key, value, updated_at)
                VALUES (@key, @value, @updated)";
            cmd.Parameters.AddWithValue("@key", key);
            cmd.Parameters.AddWithValue("@value", value);
            cmd.Parameters.AddWithValue("@updated", DateTime.UtcNow.ToString("o"));
            cmd.ExecuteNonQuery();
        }
        catch
        {
            // Ignore errors
        }
    }

    /// <summary>
    /// Clear authentication state.
    /// </summary>
    public void ClearAuthState()
    {
        try
        {
            if (!File.Exists(_dbPath))
                return;

            using var cmd = GetConnection().CreateCommand();
            cmd.CommandText = "DELETE FROM auth_state";
            cmd.ExecuteNonQuery();
        }
        catch
        {
            // Ignore errors
        }
    }

    private void EnsureTableExists()
    {
        using var cmd = GetConnection().CreateCommand();
        cmd.CommandText = @"
            CREATE TABLE IF NOT EXISTS document_status (
                file_path TEXT PRIMARY KEY,
                status TEXT NOT NULL DEFAULT 'unknown',
                job_id TEXT,
                document_id TEXT,
                document_type TEXT,
                error TEXT,
                updated_at TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS auth_state (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL,
                updated_at TEXT NOT NULL
            );";
        cmd.ExecuteNonQuery();
    }

    public void Dispose()
    {
        _connection?.Dispose();
        _connection = null;
    }
}

public enum ProcessingStatus
{
    Unknown,
    Pending,
    Processing,
    Completed,
    Failed
}
