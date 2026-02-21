create database tracking_delivery

use tracking_delivery

-- Create table
CREATE TABLE dbo.deliveries (
    id INT IDENTITY(1,1) PRIMARY KEY,
    driver_id INT NOT NULL,
    delivery_status VARCHAR(20) NOT NULL
        CHECK (delivery_status IN ('COMPLETED', 'FAILED', 'LATE')),
    attempt_timestamp DATETIME NOT NULL
);
GO

-- Insert sample data
INSERT INTO dbo.deliveries (driver_id, delivery_status, attempt_timestamp) VALUES
-- Driver 101: 10 total, 9 completed (90%) -> Reliable
(101, 'COMPLETED', '2024-09-01 09:15:00'),
(101, 'COMPLETED', '2024-09-02 10:20:00'),
(101, 'COMPLETED', '2024-09-03 11:30:00'),
(101, 'COMPLETED', '2024-09-05 08:40:00'),
(101, 'COMPLETED', '2024-09-07 14:05:00'),
(101, 'COMPLETED', '2024-09-10 16:25:00'),
(101, 'COMPLETED', '2024-09-12 12:10:00'),
(101, 'COMPLETED', '2024-09-15 09:50:00'),
(101, 'COMPLETED', '2024-09-18 17:35:00'),
(101, 'FAILED',    '2024-09-20 18:00:00'),

-- Driver 102: 6 total, 5 completed (80%) -> Not reliable
(102, 'COMPLETED', '2024-09-02 09:00:00'),
(102, 'COMPLETED', '2024-09-04 10:00:00'),
(102, 'COMPLETED', '2024-09-06 11:00:00'),
(102, 'COMPLETED', '2024-09-08 12:00:00'),
(102, 'COMPLETED', '2024-09-10 13:00:00'),
(102, 'LATE',      '2024-09-12 14:00:00'),

-- Driver 103: 5 total, 5 completed (100%) -> Reliable
(103, 'COMPLETED', '2024-09-03 08:30:00'),
(103, 'COMPLETED', '2024-09-09 09:30:00'),
(103, 'COMPLETED', '2024-09-13 10:30:00'),
(103, 'COMPLETED', '2024-09-19 11:30:00'),
(103, 'COMPLETED', '2024-09-25 12:30:00'),

-- Driver 104: only 4 completed -> Not reliable (below 5 completed)
(104, 'COMPLETED', '2024-09-05 07:45:00'),
(104, 'COMPLETED', '2024-09-11 08:45:00'),
(104, 'COMPLETED', '2024-09-17 09:45:00'),
(104, 'COMPLETED', '2024-09-23 10:45:00'),

-- Outside September (ignored in September analysis)
(101, 'FAILED',    '2024-10-01 09:00:00'),
(103, 'LATE',      '2024-08-31 22:00:00');
GO


SELECT
  driver_id as Reliable_Driver_ID,
  COUNT(*) as Total_deliveries,
  ROUND(100.0 * SUM(case when delivery_status = 'COMPLETED' 
  then 1 else 0 end) / COUNT(*), 2) as success_rate
From deliveries
Where attempt_timestamp >= '2024-09-01'
And attempt_timestamp <  '2024-10-01'
Group by driver_id
Having
SUM(case When delivery_status = 'COMPLETED' 
Then 1 else 0 end) >= 5
AND (1.0 * SUM(case when delivery_status = 'COMPLETED' 
Then 1 else 0 end) / COUNT(*)) >= 0.90
order by success_rate desc;