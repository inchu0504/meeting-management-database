-- Demo data for Meeting Management System.
-- Password hashes are intentionally NULL: authentication credentials must be
-- created by the application using a secure password-hashing library.

INSERT INTO organizations (name, slug)
VALUES ('Demo Technologies', 'demo-technologies');

INSERT INTO users (full_name, email, is_email_verified)
VALUES
('Aarav Sharma', 'aarav@example.com', TRUE),
('Diya Rao', 'diya@example.com', TRUE),
('Kabir Mehta', 'kabir@example.com', TRUE),
('Guest User', 'guest@example.com', TRUE);

INSERT INTO organization_members (organization_id, user_id, role)
VALUES
(1, 1, 'owner'),
(1, 2, 'admin'),
(1, 3, 'member');

INSERT INTO meetings (
    organization_id, host_user_id, title, description, agenda,
    meeting_code, meeting_type, status, scheduled_start, scheduled_end,
    time_zone, waiting_room_enabled, recording_enabled, max_participants
)
VALUES (
    1, 1, 'Backend Team Sync',
    'Weekly discussion for backend development progress.',
    'Review API progress; discuss database schema; assign next tasks.',
    'MTG-100001', 'scheduled', 'scheduled',
    NOW() + INTERVAL '1 day',
    NOW() + INTERVAL '1 day 1 hour',
    'Asia/Kolkata', TRUE, TRUE, 100
);

INSERT INTO meeting_recurrence (meeting_id, frequency, interval_value, days_of_week)
VALUES (1, 'weekly', 1, ARRAY[5]::SMALLINT[]);

INSERT INTO meeting_participants (meeting_id, user_id, role, attendance_status)
VALUES
(1, 1, 'host', 'invited'),
(1, 2, 'co_host', 'invited'),
(1, 3, 'participant', 'invited');

INSERT INTO meeting_invitations (
    meeting_id, invited_by_user_id, invitee_user_id, invitee_email, invitation_token
)
VALUES
(1, 1, 2, 'diya@example.com', 'demo-invite-token-0002'),
(1, 1, 3, 'kabir@example.com', 'demo-invite-token-0003');

INSERT INTO meeting_messages (meeting_id, sender_user_id, message_text)
VALUES
(1, 1, 'Hi team, please review the database schema before the meeting.'),
(1, 2, 'Sure, I will review the tables and relationships.');
