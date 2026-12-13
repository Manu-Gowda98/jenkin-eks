output "dashboard_name" { value = aws_cloudwatch_dashboard.this.dashboard_name }
output "rds_cpu_alarm_name" { value = aws_cloudwatch_metric_alarm.rds_cpu.alarm_name }
