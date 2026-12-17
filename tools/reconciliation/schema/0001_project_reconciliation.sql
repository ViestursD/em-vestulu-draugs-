-- Project reconciliation pilot: D1 schema
-- Migration 0001. Metadata only; source contents remain in GitHub/R2/local storage.
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS projects (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  repository_full_name TEXT,
  default_branch TEXT,
  status TEXT NOT NULL DEFAULT 'active'
    CHECK (status IN ('active','paused','archived')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE TABLE IF NOT EXISTS source_snapshots (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL REFERENCES projects(id),
  source_type TEXT NOT NULL
    CHECK (source_type IN ('local','github','r2_archive')),
  source_locator TEXT NOT NULL,
  branch_name TEXT,
  commit_sha TEXT,
  manifest_r2_key TEXT,
  file_count INTEGER NOT NULL DEFAULT 0,
  total_bytes INTEGER NOT NULL DEFAULT 0,
  manifest_sha256 TEXT,
  status TEXT NOT NULL DEFAULT 'captured'
    CHECK (status IN ('captured','verified','failed','superseded')),
  captured_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  metadata_json TEXT NOT NULL DEFAULT '{}'
);

CREATE INDEX IF NOT EXISTS idx_snapshots_project
  ON source_snapshots(project_id, captured_at);

CREATE TABLE IF NOT EXISTS snapshot_files (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  snapshot_id TEXT NOT NULL REFERENCES source_snapshots(id) ON DELETE CASCADE,
  path TEXT NOT NULL,
  entry_type TEXT NOT NULL DEFAULT 'file'
    CHECK (entry_type IN ('file','directory','symlink','submodule')),
  size_bytes INTEGER,
  sha256 TEXT,
  git_blob_sha TEXT,
  is_sensitive INTEGER NOT NULL DEFAULT 0 CHECK (is_sensitive IN (0,1)),
  read_status TEXT NOT NULL DEFAULT 'ok'
    CHECK (read_status IN ('ok','skipped_sensitive','unreadable','not_applicable')),
  UNIQUE(snapshot_id, path)
);

CREATE INDEX IF NOT EXISTS idx_snapshot_files_path
  ON snapshot_files(path);

CREATE TABLE IF NOT EXISTS comparisons (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL REFERENCES projects(id),
  left_snapshot_id TEXT NOT NULL REFERENCES source_snapshots(id),
  right_snapshot_id TEXT NOT NULL REFERENCES source_snapshots(id),
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','running','completed','failed','review_required')),
  summary_json TEXT NOT NULL DEFAULT '{}',
  started_at TEXT,
  completed_at TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  CHECK (left_snapshot_id <> right_snapshot_id)
);

CREATE TABLE IF NOT EXISTS file_differences (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  comparison_id TEXT NOT NULL REFERENCES comparisons(id) ON DELETE CASCADE,
  path TEXT NOT NULL,
  difference_type TEXT NOT NULL
    CHECK (difference_type IN (
      'same','only_left','only_right','different',
      'sensitive_skipped','unreadable','type_changed'
    )),
  left_sha256 TEXT,
  right_sha256 TEXT,
  left_size_bytes INTEGER,
  right_size_bytes INTEGER,
  resolution_status TEXT NOT NULL DEFAULT 'unresolved'
    CHECK (resolution_status IN ('unresolved','accepted_left','accepted_right','merged','not_applicable')),
  resolution_note TEXT,
  resolved_by TEXT,
  resolved_at TEXT,
  UNIQUE(comparison_id, path)
);

CREATE INDEX IF NOT EXISTS idx_differences_status
  ON file_differences(comparison_id, resolution_status);

CREATE TABLE IF NOT EXISTS audit_events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_id TEXT REFERENCES projects(id),
  actor TEXT NOT NULL DEFAULT 'system',
  event_type TEXT NOT NULL,
  target_type TEXT,
  target_id TEXT,
  details_json TEXT NOT NULL DEFAULT '{}',
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

CREATE INDEX IF NOT EXISTS idx_audit_project_time
  ON audit_events(project_id, created_at);
