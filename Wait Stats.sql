SELECT
wait_type,
wait_time_ms / 1000.0 AS WaitTimeSeconds,
(wait_time_ms - signal_wait_time_ms) / 1000.0 AS ResourceWaitSeconds,
signal_wait_time_ms / 1000.0 AS SignalWaitSeconds,
waiting_tasks_count AS WaitCount
FROM sys.dm_os_wait_stats
--ORDER BY wait_time_ms DESC;
order by 1;