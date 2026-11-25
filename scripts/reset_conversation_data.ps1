# Reset Conversation Data Script
# Clears chat sessions, messages, tasks, events, and memories while preserving users and user configs.

Write-Host "Resetting conversation, memory, and task data in PostgreSQL..." -ForegroundColor Cyan

$truncateQuery = @"
TRUNCATE TABLE tasks, user_events, messages, user_short_term_memory, user_emotional_profiles, user_knowledge_base, chat_sessions CASCADE;
SELECT 'users' as tbl, count(*) FROM users
UNION ALL SELECT 'user_configs', count(*) FROM user_configs
UNION ALL SELECT 'chat_sessions', count(*) FROM chat_sessions
UNION ALL SELECT 'messages', count(*) FROM messages
UNION ALL SELECT 'tasks', count(*) FROM tasks
UNION ALL SELECT 'user_events', count(*) FROM user_events
UNION ALL SELECT 'user_short_term_memory', count(*) FROM user_short_term_memory
UNION ALL SELECT 'user_emotional_profiles', count(*) FROM user_emotional_profiles
UNION ALL SELECT 'user_knowledge_base', count(*) FROM user_knowledge_base;
"@

docker exec cortex-pg-db psql -U postgres -d cortex-assistant-db -c "$truncateQuery"

Write-Host "Clearing pending tasks (Redis DB 1) and scheduled events (Redis DB 3)..." -ForegroundColor Cyan
docker exec cortex-redis-db redis-cli -n 1 FLUSHDB | Out-Null
docker exec cortex-redis-db redis-cli -n 3 FLUSHDB | Out-Null

Write-Host "Database reset complete. User accounts and settings remain intact." -ForegroundColor Green
