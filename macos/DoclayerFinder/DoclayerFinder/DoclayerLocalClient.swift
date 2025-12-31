import Foundation
import SQLite3

/// Client for reading local Doclayer status from SQLite database.
/// Used by Finder extension for icon badges and menu state.
class DoclayerLocalClient {
    
    private let dbPath: String
    private var db: OpaquePointer?
    
    enum ProcessingStatus: String {
        case unknown
        case pending
        case processing
        case completed
        case failed
    }
    
    init() {
        // Match path used by Python CLI: ~/.doclayer/status.db
        let home = FileManager.default.homeDirectoryForCurrentUser
        let doclayerDir = home.appendingPathComponent(".doclayer")
        
        // Create directory if needed
        try? FileManager.default.createDirectory(at: doclayerDir, withIntermediateDirectories: true)
        
        dbPath = doclayerDir.appendingPathComponent("status.db").path
        openDatabase()
    }
    
    deinit {
        sqlite3_close(db)
    }
    
    private func openDatabase() {
        if sqlite3_open(dbPath, &db) != SQLITE_OK {
            print("Error opening database")
            return
        }
        
        // Ensure tables exist
        let createSQL = """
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
            );
        """
        
        var errMsg: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(db, createSQL, nil, nil, &errMsg) != SQLITE_OK {
            if let msg = errMsg {
                print("Error creating tables: \(String(cString: msg))")
                sqlite3_free(errMsg)
            }
        }
    }
    
    // MARK: - Document Status
    
    func getFileStatus(_ path: String) -> ProcessingStatus {
        let query = "SELECT status FROM document_status WHERE file_path = ?"
        var stmt: OpaquePointer?
        
        guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else {
            return .unknown
        }
        
        defer { sqlite3_finalize(stmt) }
        
        sqlite3_bind_text(stmt, 1, path, -1, nil)
        
        if sqlite3_step(stmt) == SQLITE_ROW {
            if let cString = sqlite3_column_text(stmt, 0) {
                let status = String(cString: cString)
                return ProcessingStatus(rawValue: status) ?? .unknown
            }
        }
        
        return .unknown
    }
    
    func setFileStatus(_ path: String, status: ProcessingStatus, jobId: String? = nil) {
        let now = ISO8601DateFormatter().string(from: Date())
        let query = """
            INSERT OR REPLACE INTO document_status 
                (file_path, status, job_id, updated_at)
            VALUES (?, ?, ?, ?)
        """
        var stmt: OpaquePointer?
        
        guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else {
            return
        }
        
        defer { sqlite3_finalize(stmt) }
        
        sqlite3_bind_text(stmt, 1, path, -1, nil)
        sqlite3_bind_text(stmt, 2, status.rawValue, -1, nil)
        sqlite3_bind_text(stmt, 3, jobId, -1, nil)
        sqlite3_bind_text(stmt, 4, now, -1, nil)
        
        sqlite3_step(stmt)
    }
    
    func clearFileStatus(_ path: String) {
        let query = "DELETE FROM document_status WHERE file_path = ?"
        var stmt: OpaquePointer?
        
        guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else {
            return
        }
        
        defer { sqlite3_finalize(stmt) }
        
        sqlite3_bind_text(stmt, 1, path, -1, nil)
        sqlite3_step(stmt)
    }
    
    // MARK: - Authentication State
    
    func isAuthenticated() -> Bool {
        let query = "SELECT value FROM auth_state WHERE key IN ('token', 'api_key') LIMIT 1"
        var stmt: OpaquePointer?
        
        guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else {
            return false
        }
        
        defer { sqlite3_finalize(stmt) }
        
        if sqlite3_step(stmt) == SQLITE_ROW {
            if let cString = sqlite3_column_text(stmt, 0) {
                return !String(cString: cString).isEmpty
            }
        }
        
        return false
    }
    
    func getUserEmail() -> String? {
        let query = "SELECT value FROM auth_state WHERE key = 'user_email'"
        var stmt: OpaquePointer?
        
        guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else {
            return nil
        }
        
        defer { sqlite3_finalize(stmt) }
        
        if sqlite3_step(stmt) == SQLITE_ROW {
            if let cString = sqlite3_column_text(stmt, 0) {
                return String(cString: cString)
            }
        }
        
        return nil
    }
    
    func setAuthState(key: String, value: String) {
        let now = ISO8601DateFormatter().string(from: Date())
        let query = """
            INSERT OR REPLACE INTO auth_state (key, value, updated_at)
            VALUES (?, ?, ?)
        """
        var stmt: OpaquePointer?
        
        guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else {
            return
        }
        
        defer { sqlite3_finalize(stmt) }
        
        sqlite3_bind_text(stmt, 1, key, -1, nil)
        sqlite3_bind_text(stmt, 2, value, -1, nil)
        sqlite3_bind_text(stmt, 3, now, -1, nil)
        
        sqlite3_step(stmt)
    }
    
    func clearAuthState() {
        let query = "DELETE FROM auth_state"
        sqlite3_exec(db, query, nil, nil, nil)
    }
}
