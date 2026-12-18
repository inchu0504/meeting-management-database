-- Meeting Management System
-- PostgreSQL schema for a NestJS backend.
-- Run this file against an empty database.

CREATE TABLE organizations (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    slug VARCHAR(160) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT,
    profile_photo_url TEXT,
    time_zone VARCHAR(80) NOT NULL DEFAULT 'Asia/Kolkata',
    preferred_language VARCHAR(10) NOT NULL DEFAULT 'en',
    is_email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    account_status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (account_status IN ('active', 'suspended', 'deleted')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE organization_members (
    id BIGSERIAL PRIMARY KEY,
    organization_id BIGINT NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL DEFAULT 'member'
        CHECK (role IN ('owner', 'admin', 'member')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (organization_id, user_id)
);

CREATE TABLE meetings (
    id BIGSERIAL PRIMARY KEY,
    organization_id BIGINT REFERENCES organizations(id) ON DELETE SET NULL,
    host_user_id BIGINT NOT NULL REFERENCES users(id),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    agenda TEXT,
    meeting_code VARCHAR(20) NOT NULL UNIQUE,
    passcode_hash TEXT,
    meeting_type VARCHAR(20) NOT NULL DEFAULT 'scheduled'
        CHECK (meeting_type IN ('instant', 'scheduled', 'personal')),
    status VARCHAR(20) NOT NULL DEFAULT 'scheduled'
        CHECK (status IN ('scheduled', 'live', 'completed', 'cancelled')),
    scheduled_start TIMESTAMPTZ,
    scheduled_end TIMESTAMPTZ,
    time_zone VARCHAR(80) NOT NULL DEFAULT 'Asia/Kolkata',
    actual_start TIMESTAMPTZ,
    actual_end TIMESTAMPTZ,
    waiting_room_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    recording_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    allow_participant_screen_share BOOLEAN NOT NULL DEFAULT FALSE,
    max_participants INTEGER NOT NULL DEFAULT 100 CHECK (max_participants > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (scheduled_end IS NULL OR scheduled_start IS NULL OR scheduled_end > scheduled_start),
    CHECK (actual_end IS NULL OR actual_start IS NULL OR actual_end >= actual_start)
);

CREATE TABLE meeting_recurrence (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL UNIQUE REFERENCES meetings(id) ON DELETE CASCADE,
    frequency VARCHAR(20) NOT NULL
        CHECK (frequency IN ('daily', 'weekly', 'monthly', 'custom')),
    interval_value INTEGER NOT NULL DEFAULT 1 CHECK (interval_value > 0),
    days_of_week SMALLINT[],
    recurrence_end_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE meeting_participants (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
    user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    guest_name VARCHAR(150),
    guest_email VARCHAR(255),
    role VARCHAR(20) NOT NULL DEFAULT 'participant'
        CHECK (role IN ('host', 'co_host', 'participant', 'guest')),
    attendance_status VARCHAR(20) NOT NULL DEFAULT 'invited'
        CHECK (attendance_status IN ('invited', 'waiting', 'admitted', 'joined', 'left', 'declined', 'removed')),
    joined_at TIMESTAMPTZ,
    left_at TIMESTAMPTZ,
    invited_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (user_id IS NOT NULL OR guest_name IS NOT NULL),
    UNIQUE (meeting_id, user_id)
);

CREATE TABLE meeting_invitations (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
    invited_by_user_id BIGINT NOT NULL REFERENCES users(id),
    invitee_user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    invitee_email VARCHAR(255),
    invitation_token VARCHAR(200) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'accepted', 'declined', 'expired', 'revoked')),
    sent_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    responded_at TIMESTAMPTZ,
    CHECK (invitee_user_id IS NOT NULL OR invitee_email IS NOT NULL)
);

CREATE TABLE waiting_room_entries (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
    participant_id BIGINT NOT NULL REFERENCES meeting_participants(id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL DEFAULT 'waiting'
        CHECK (status IN ('waiting', 'admitted', 'rejected')),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    handled_at TIMESTAMPTZ,
    handled_by_user_id BIGINT REFERENCES users(id),
    UNIQUE (meeting_id, participant_id)
);

CREATE TABLE meeting_recordings (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
    recorded_by_user_id BIGINT NOT NULL REFERENCES users(id),
    storage_key TEXT NOT NULL,
    file_url TEXT,
    duration_seconds INTEGER CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
    file_size_bytes BIGINT CHECK (file_size_bytes IS NULL OR file_size_bytes >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'processing'
        CHECK (status IN ('processing', 'ready', 'failed', 'deleted')),
    consent_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    share_token VARCHAR(200) UNIQUE,
    share_expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE meeting_transcripts (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
    recording_id BIGINT REFERENCES meeting_recordings(id) ON DELETE SET NULL,
    language_code VARCHAR(10) NOT NULL DEFAULT 'en',
    transcript_text TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'completed'
        CHECK (status IN ('processing', 'completed', 'failed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE meeting_messages (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
    sender_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    sender_guest_name VARCHAR(150),
    recipient_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    message_text TEXT NOT NULL,
    message_type VARCHAR(20) NOT NULL DEFAULT 'text'
        CHECK (message_type IN ('text', 'file', 'system')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    edited_at TIMESTAMPTZ,
    deleted_at TIMESTAMPTZ,
    CHECK (sender_user_id IS NOT NULL OR sender_guest_name IS NOT NULL)
);

CREATE TABLE meeting_files (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
    uploaded_by_user_id BIGINT NOT NULL REFERENCES users(id),
    message_id BIGINT REFERENCES meeting_messages(id) ON DELETE SET NULL,
    file_name VARCHAR(255) NOT NULL,
    storage_key TEXT NOT NULL,
    mime_type VARCHAR(150),
    file_size_bytes BIGINT CHECK (file_size_bytes IS NULL OR file_size_bytes >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_meetings_host_start ON meetings(host_user_id, scheduled_start);
CREATE INDEX idx_meetings_org_start ON meetings(organization_id, scheduled_start);
CREATE INDEX idx_meetings_status_start ON meetings(status, scheduled_start);
CREATE INDEX idx_participants_meeting ON meeting_participants(meeting_id);
CREATE INDEX idx_participants_user ON meeting_participants(user_id);
CREATE INDEX idx_invitations_meeting_status ON meeting_invitations(meeting_id, status);
CREATE INDEX idx_messages_meeting_created ON meeting_messages(meeting_id, created_at);
CREATE INDEX idx_recordings_meeting ON meeting_recordings(meeting_id);
