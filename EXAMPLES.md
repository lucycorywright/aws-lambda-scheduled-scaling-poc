# Example Scheduled Scaling Configurations
# Copy and paste these into your terraform.tfvars or reference them as examples

# Example 1: Basic Peak Hour Scaling (8 AM - 6 PM)
# Ideal for business hours traffic patterns
example_1_basic_peak_hour = [
  {
    name                        = "scale-up-morning"
    description                 = "Scale up at 8 AM UTC"
    schedule_expression         = "cron(0 8 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 1000
  },
  {
    name                        = "scale-down-evening"
    description                 = "Scale down at 6 PM UTC"
    schedule_expression         = "cron(0 18 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 5
    max_execution_environments  = 20
  }
]

# Example 2: Off-Peak Deactivation (Night + Weekend)
# Sets resources to zero during off-peak times
example_2_off_peak_deactivation = [
  {
    name                        = "deactivate-10pm"
    description                 = "Deactivate at 10 PM UTC"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 0
    max_execution_environments  = 0
  },
  {
    name                        = "reactivate-7am"
    description                 = "Reactivate at 7 AM UTC"
    schedule_expression         = "cron(0 7 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 20
  }
]

# Example 3: Weekday vs Weekend Differential
# Different scaling for business days vs weekends
example_3_weekday_vs_weekend = [
  {
    name                        = "weekday-morning-scale-up"
    description                 = "Scale up Mon-Fri at 7 AM UTC"
    schedule_expression         = "cron(0 7 ? * MON-FRI *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 150
    max_execution_environments  = 1500
  },
  {
    name                        = "weekday-evening-scale-down"
    description                 = "Scale down Mon-Fri at 7 PM UTC"
    schedule_expression         = "cron(0 19 ? * MON-FRI *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 100
  },
  {
    name                        = "weekend-minimal"
    description                 = "Minimal scaling on weekends"
    schedule_expression         = "cron(0 0 ? * SAT *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 5
    max_execution_environments  = 50
  },
  {
    name                        = "weekend-reactivate"
    description                 = "Reactivate on Monday morning"
    schedule_expression         = "cron(0 6 ? * MON *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 500
  }
]

# Example 4: Gradual Throughout-Day Scaling
# Multiple scaling tiers for more granular control
example_4_gradual_scaling = [
  {
    name                        = "stage1-0600"
    description                 = "6 AM: Start ramping up"
    schedule_expression         = "cron(0 6 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 200
  },
  {
    name                        = "stage2-0800"
    description                 = "8 AM: Ramp to medium"
    schedule_expression         = "cron(0 8 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 500
  },
  {
    name                        = "stage3-0900"
    description                 = "9 AM: Full peak capacity"
    schedule_expression         = "cron(0 9 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 200
    max_execution_environments  = 2000
  },
  {
    name                        = "stage4-1300"
    description                 = "1 PM: Afternoon peak"
    schedule_expression         = "cron(0 13 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 150
    max_execution_environments  = 1500
  },
  {
    name                        = "stage5-1700"
    description                 = "5 PM: Evening scale-down"
    schedule_expression         = "cron(0 17 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 300
  },
  {
    name                        = "stage6-1900"
    description                 = "7 PM: Further scale-down"
    schedule_expression         = "cron(0 19 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 50
  },
  {
    name                        = "stage7-2200"
    description                 = "10 PM: Off-peak minimal"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 0
    max_execution_environments  = 0
  }
]

# Example 5: Global 24/7 Operations (High Traffic)
# Maintains higher baseline with peaks during regional business hours
example_5_global_24_7 = [
  {
    name                        = "asia-peak-0800"
    description                 = "Asia business hours peak (8 AM UTC+8 = 12 AM UTC)"
    schedule_expression         = "cron(0 0 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 500
  },
  {
    name                        = "europe-peak-0900"
    description                 = "Europe business hours peak (9 AM UTC)"
    schedule_expression         = "cron(0 9 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 150
    max_execution_environments  = 1000
  },
  {
    name                        = "americas-peak-1400"
    description                 = "Americas business hours peak (2 PM UTC)"
    schedule_expression         = "cron(0 14 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 200
    max_execution_environments  = 1500
  },
  {
    name                        = "global-baseline"
    description                 = "Off-peak baseline (10 PM UTC)"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 20
    max_execution_environments  = 100
  }
]

# Example 6: E-Commerce / Black Friday Scaling
# Additional peak capacity for promotional events
example_6_ecommerce_peaks = [
  {
    name                        = "normal-hours"
    description                 = "9 AM - 9 PM: Normal business"
    schedule_expression         = "cron(0 9 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 800
  },
  {
    name                        = "peak-hours"
    description                 = "12 PM - 8 PM: Expected peak traffic"
    schedule_expression         = "cron(0 12 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 300
    max_execution_environments  = 3000
  },
  {
    name                        = "evening-scale"
    description                 = "8 PM: Evening scale-down"
    schedule_expression         = "cron(0 20 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 200
  },
  {
    name                        = "off-peak"
    description                 = "10 PM - 9 AM: Off-peak"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 50
  },
  {
    # Black Friday - first Friday in November
    name                        = "black-friday-mega-peak"
    description                 = "Black Friday promotion peak"
    schedule_expression         = "cron(0 8 ? 11 FRI#1 *)"  # First Friday in Nov
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 1000
    max_execution_environments  = 10000
  },
  {
    name                        = "black-friday-end"
    description                 = "Black Friday scale-down at midnight"
    schedule_expression         = "cron(0 0 ? 11 SAT#1 *)"  # Day after Black Friday
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 200
  }
]

# Example 7: Low-Traffic Development/Testing
# Minimal resource allocation for dev environment
example_7_dev_testing = [
  {
    name                        = "dev-always-on"
    description                 = "Always-on minimal configuration"
    schedule_expression         = "rate(24 hours)"  # Runs every 24 hours (redundant but safe)
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 1
    max_execution_environments  = 5
  }
]

# Example 8: Disaster Recovery / High Availability
# Maintains high capacity for critical services
example_8_disaster_recovery = [
  {
    name                        = "ha-baseline"
    description                 = "High availability baseline"
    schedule_expression         = "rate(24 hours)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 500
    max_execution_environments  = 5000
  },
  {
    name                        = "ha-surge-period"
    description                 = "Additional surge capacity during business hours"
    schedule_expression         = "cron(0 8 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 1000
    max_execution_environments  = 10000
  }
]

# Timezone Reference for scheduler_timezone variable
# UTC: Coordinated Universal Time
# US/Eastern: Eastern Time (ET)
# US/Central: Central Time (CT)
# US/Mountain: Mountain Time (MT)
# US/Pacific: Pacific Time (PT)
# Europe/London: Greenwich Mean Time (GMT/BST)
# Europe/Paris: Central European Time (CET/CEST)
# Asia/Tokyo: Japan Standard Time (JST)
# Asia/Singapore: Singapore Standard Time (SGT)
# Australia/Sydney: Australian Eastern Time (AET)

# Cron Expression Cheat Sheet
# ┌───────────── minute (0 - 59)
# │ ┌───────────── hour (0 - 23)
# │ │ ┌───────────── day of month (1 - 31)
# │ │ │ ┌───────────── month (1 - 12)
# │ │ │ │ ┌───────────── day of week (0 - 6) (Sunday to Saturday; 7 is also Sunday)
# │ │ │ │ │ ┌───────────── year (1970 - 2199)
# │ │ │ │ │ │
# │ │ │ │ │ │
# * * * * ? *

# Examples:
# cron(0 8 * * ? *)        → 8:00 AM every day
# cron(0 0 1 * ? *)        → 12:00 AM on the 1st of every month
# cron(0 12 ? * FRI *)     → 12:00 PM every Friday
# cron(0 9 ? * MON-FRI *)  → 9:00 AM Monday through Friday
# rate(30 minutes)         → Every 30 minutes
# rate(1 hour)             → Every hour
# rate(1 day)              → Every day
