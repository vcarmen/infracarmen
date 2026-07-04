# Stage 3 observability view. One dashboard connects service, container, load
# balancer, database, and application signals for the scaling exercise.

# CloudWatch dashboards accept a JSON document; jsonencode lets Terraform build
# that document from HCL values and remote-state outputs.
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-platform"

  dashboard_body = jsonencode({
    # Open the workshop dashboard on recent data and keep five-minute points.
    start          = "-PT30M"
    periodOverride = "inherit"
    widgets = [
      # Start with user-visible traffic and availability.
      {
        type   = "text"
        x      = 0
        y      = 0
        width  = 24
        height = 2
        properties = {
          markdown   = "## 1. Application Traffic & Availability\nNumber cards show the current state; the graph shows requests increasing over time."
          background = "transparent"
        }
      },
      # Request count shows whether the activity generator is reaching the ALB.
      {
        type   = "metric"
        x      = 0
        y      = 2
        width  = 8
        height = 6
        properties = {
          title                = "ALB Requests"
          view                 = "singleValue"
          region               = "us-east-1"
          period               = 300
          timezone             = "-0400"
          stat                 = "Sum"
          setPeriodToTimeRange = false
          metrics = [[
            "AWS/ApplicationELB",
            "RequestCount",
            "LoadBalancer",
            data.terraform_remote_state.service.outputs.alb_arn_suffix,
          ]]
        }
      },
      # Healthy targets should match the ECS running-task count after scaling.
      {
        type   = "metric"
        x      = 8
        y      = 2
        width  = 8
        height = 6
        properties = {
          title                = "Healthy Targets"
          view                 = "singleValue"
          region               = "us-east-1"
          period               = 300
          timezone             = "-0400"
          stat                 = "Average"
          setPeriodToTimeRange = false
          metrics = [[
            "AWS/ApplicationELB",
            "HealthyHostCount",
            "LoadBalancer",
            data.terraform_remote_state.service.outputs.alb_arn_suffix,
            "TargetGroup",
            data.terraform_remote_state.service.outputs.target_group_arn_suffix,
          ]]
        }
      },
      # Any unhealthy target indicates a task that cannot serve requests.
      {
        type   = "metric"
        x      = 16
        y      = 2
        width  = 8
        height = 6
        properties = {
          title                = "Unhealthy Targets"
          view                 = "singleValue"
          region               = "us-east-1"
          period               = 300
          timezone             = "-0400"
          stat                 = "Maximum"
          setPeriodToTimeRange = false
          metrics = [[
            "AWS/ApplicationELB",
            "UnHealthyHostCount",
            "LoadBalancer",
            data.terraform_remote_state.service.outputs.alb_arn_suffix,
            "TargetGroup",
            data.terraform_remote_state.service.outputs.target_group_arn_suffix,
          ]]
        }
      },
      # The trend makes the activity generator's cumulative request pattern visible.
      {
        type   = "metric"
        x      = 0
        y      = 8
        width  = 24
        height = 6
        properties = {
          title    = "ALB Requests Over Time"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Sum"
          metrics = [[
            "AWS/ApplicationELB",
            "RequestCount",
            "LoadBalancer",
            data.terraform_remote_state.service.outputs.alb_arn_suffix,
          ]]
        }
      },
      # Scaling state follows availability because it explains changes in capacity.
      {
        type   = "text"
        x      = 0
        y      = 14
        width  = 24
        height = 2
        properties = {
          markdown   = "## 2. ECS Scaling State\nDesired, running, and pending tasks show progress from one task to two."
          background = "transparent"
        }
      },
      # Desired tasks are the capacity requested in Terraform.
      {
        type   = "metric"
        x      = 0
        y      = 16
        width  = 8
        height = 6
        properties = {
          title                = "Desired Tasks"
          view                 = "singleValue"
          region               = "us-east-1"
          period               = 300
          timezone             = "-0400"
          stat                 = "Maximum"
          setPeriodToTimeRange = false
          metrics = [[
            "ECS/ContainerInsights",
            "DesiredTaskCount",
            "ClusterName",
            data.terraform_remote_state.service.outputs.cluster_name,
            "ServiceName",
            data.terraform_remote_state.service.outputs.service_name,
          ]]
        }
      },
      # Running tasks are the capacity currently available to the service.
      {
        type   = "metric"
        x      = 8
        y      = 16
        width  = 8
        height = 6
        properties = {
          title                = "Running Tasks"
          view                 = "singleValue"
          region               = "us-east-1"
          period               = 300
          timezone             = "-0400"
          stat                 = "Maximum"
          setPeriodToTimeRange = false
          metrics = [[
            "ECS/ContainerInsights",
            "RunningTaskCount",
            "ClusterName",
            data.terraform_remote_state.service.outputs.cluster_name,
            "ServiceName",
            data.terraform_remote_state.service.outputs.service_name,
          ]]
        }
      },
      # Pending tasks expose the transition while ECS adds or replaces capacity.
      {
        type   = "metric"
        x      = 16
        y      = 16
        width  = 8
        height = 6
        properties = {
          title                = "Pending Tasks"
          view                 = "singleValue"
          region               = "us-east-1"
          period               = 300
          timezone             = "-0400"
          stat                 = "Maximum"
          setPeriodToTimeRange = false
          metrics = [[
            "ECS/ContainerInsights",
            "PendingTaskCount",
            "ClusterName",
            data.terraform_remote_state.service.outputs.cluster_name,
            "ServiceName",
            data.terraform_remote_state.service.outputs.service_name,
          ]]
        }
      },
      # Separate CPU from memory so participants compare like-for-like metrics.
      {
        type   = "text"
        x      = 0
        y      = 22
        width  = 24
        height = 2
        properties = {
          markdown   = "## 3. ECS CPU Usage\nCompare CPU units used by the service with its reservation, then inspect each container."
          background = "transparent"
        }
      },
      # Service totals compare actual CPU units with the task reservations.
      {
        type   = "metric"
        x      = 0
        y      = 24
        width  = 12
        height = 6
        properties = {
          title    = "ECS CPU Used vs Reserved"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Average"
          metrics = [
            [
              "ECS/ContainerInsights",
              "CpuUtilized",
              "ClusterName",
              data.terraform_remote_state.service.outputs.cluster_name,
              "ServiceName",
              data.terraform_remote_state.service.outputs.service_name,
              { label = "Used CPU units" },
            ],
            [
              "ECS/ContainerInsights",
              "CpuReserved",
              "ClusterName",
              data.terraform_remote_state.service.outputs.cluster_name,
              "ServiceName",
              data.terraform_remote_state.service.outputs.service_name,
              { label = "Reserved CPU units" },
            ],
          ]
        }
      },
      # SEARCH discovers task IDs dynamically, including the new scaled task.
      {
        type   = "metric"
        x      = 12
        y      = 24
        width  = 12
        height = 6
        properties = {
          title    = "Container CPU by Task"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          metrics = [[{
            expression = "SEARCH('{ECS/ContainerInsights,ClusterName,ServiceName,TaskId,ContainerName} MetricName=\"ContainerCpuUtilization\" ClusterName=\"${data.terraform_remote_state.service.outputs.cluster_name}\" ServiceName=\"${data.terraform_remote_state.service.outputs.service_name}\"', 'Average', 300)"
            id         = "container_cpu"
          }]]
        }
      },
      # Memory gets a separate section because it has different limits and behavior.
      {
        type   = "text"
        x      = 0
        y      = 30
        width  = 24
        height = 2
        properties = {
          markdown   = "## 4. ECS Memory Usage\nCompare memory used by the service with its reservation, then inspect each container."
          background = "transparent"
        }
      },
      # Service totals compare actual memory with the task reservations.
      {
        type   = "metric"
        x      = 0
        y      = 32
        width  = 12
        height = 6
        properties = {
          title    = "ECS Memory Used vs Reserved"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Average"
          metrics = [
            [
              "ECS/ContainerInsights",
              "MemoryUtilized",
              "ClusterName",
              data.terraform_remote_state.service.outputs.cluster_name,
              "ServiceName",
              data.terraform_remote_state.service.outputs.service_name,
              { label = "Used MiB" },
            ],
            [
              "ECS/ContainerInsights",
              "MemoryReserved",
              "ClusterName",
              data.terraform_remote_state.service.outputs.cluster_name,
              "ServiceName",
              data.terraform_remote_state.service.outputs.service_name,
              { label = "Reserved MiB" },
            ],
          ]
        }
      },
      # Each task/container gets its own memory-utilization series.
      {
        type   = "metric"
        x      = 12
        y      = 32
        width  = 12
        height = 6
        properties = {
          title    = "Container Memory by Task"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          metrics = [[{
            expression = "SEARCH('{ECS/ContainerInsights,ClusterName,ServiceName,TaskId,ContainerName} MetricName=\"ContainerMemoryUtilization\" ClusterName=\"${data.terraform_remote_state.service.outputs.cluster_name}\" ServiceName=\"${data.terraform_remote_state.service.outputs.service_name}\"', 'Average', 300)"
            id         = "container_memory"
          }]]
        }
      },
      # Network usage connects incoming requests to work performed by ECS.
      {
        type   = "text"
        x      = 0
        y      = 38
        width  = 24
        height = 2
        properties = {
          markdown   = "## 5. ECS Network Traffic\nReceived and transmitted bytes show the service traffic generated by the workshop activity script."
          background = "transparent"
        }
      },
      # Network throughput is scoped to this cluster and service.
      {
        type   = "metric"
        x      = 0
        y      = 40
        width  = 24
        height = 6
        properties = {
          title    = "ECS Network Received and Transmitted"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Average"
          metrics = [
            [
              "ECS/ContainerInsights",
              "NetworkRxBytes",
              "ClusterName",
              data.terraform_remote_state.service.outputs.cluster_name,
              "ServiceName",
              data.terraform_remote_state.service.outputs.service_name,
              { label = "Received bytes/second" },
            ],
            [
              "ECS/ContainerInsights",
              "NetworkTxBytes",
              "ClusterName",
              data.terraform_remote_state.service.outputs.cluster_name,
              "ServiceName",
              data.terraform_remote_state.service.outputs.service_name,
              { label = "Transmitted bytes/second" },
            ],
          ]
        }
      },
      # Database metrics follow compute because requests flow from ECS to RDS.
      {
        type   = "text"
        x      = 0
        y      = 46
        width  = 24
        height = 2
        properties = {
          markdown   = "## 6. Database Health & Capacity\nConnections and CPU show activity; memory, storage, and IOPS show resource use."
          background = "transparent"
        }
      },
      # Connections are a current-value card rather than a mixed-unit graph.
      {
        type   = "metric"
        x      = 0
        y      = 48
        width  = 6
        height = 6
        properties = {
          title                = "RDS Connections"
          view                 = "singleValue"
          region               = "us-east-1"
          period               = 300
          timezone             = "-0400"
          stat                 = "Average"
          setPeriodToTimeRange = false
          metrics = [[
            "AWS/RDS",
            "DatabaseConnections",
            "DBInstanceIdentifier",
            data.terraform_remote_state.network.outputs.db_instance_identifier,
          ]]
        }
      },
      # CPU is separate so its percentage scale remains readable.
      {
        type   = "metric"
        x      = 6
        y      = 48
        width  = 6
        height = 6
        properties = {
          title    = "RDS CPU"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Average"
          metrics = [[
            "AWS/RDS",
            "CPUUtilization",
            "DBInstanceIdentifier",
            data.terraform_remote_state.network.outputs.db_instance_identifier,
          ]]
        }
      },
      # Available memory is independent from the much larger storage value.
      {
        type   = "metric"
        x      = 12
        y      = 48
        width  = 6
        height = 6
        properties = {
          title    = "RDS Freeable Memory"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Average"
          metrics = [[
            "AWS/RDS",
            "FreeableMemory",
            "DBInstanceIdentifier",
            data.terraform_remote_state.network.outputs.db_instance_identifier,
          ]]
        }
      },
      # Free storage gets its own scale and trend.
      {
        type   = "metric"
        x      = 18
        y      = 48
        width  = 6
        height = 6
        properties = {
          title    = "RDS Free Storage"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Average"
          metrics = [[
            "AWS/RDS",
            "FreeStorageSpace",
            "DBInstanceIdentifier",
            data.terraform_remote_state.network.outputs.db_instance_identifier,
          ]]
        }
      },
      # Reads and writes correspond to invoice retrieval and creation activity.
      {
        type   = "metric"
        x      = 0
        y      = 54
        width  = 24
        height = 6
        properties = {
          title    = "RDS Read and Write IOPS"
          view     = "timeSeries"
          region   = "us-east-1"
          period   = 300
          timezone = "-0400"
          stat     = "Average"
          metrics = [
            [
              "AWS/RDS",
              "ReadIOPS",
              "DBInstanceIdentifier",
              data.terraform_remote_state.network.outputs.db_instance_identifier,
              { label = "Read IOPS" },
            ],
            [
              "AWS/RDS",
              "WriteIOPS",
              "DBInstanceIdentifier",
              data.terraform_remote_state.network.outputs.db_instance_identifier,
              { label = "Write IOPS" },
            ],
          ]
        }
      },
      # Logs come last because they explain changes already seen in the metrics.
      {
        type   = "text"
        x      = 0
        y      = 60
        width  = 24
        height = 2
        properties = {
          markdown   = "## 7. Application Logs\nUse recent messages to correlate application behavior with metric changes."
          background = "transparent"
        }
      },
      # Hide routine health checks so the table highlights workshop activity.
      {
        type   = "log"
        x      = 0
        y      = 62
        width  = 24
        height = 6
        properties = {
          title  = "Recent Application Logs"
          region = "us-east-1"
          view   = "table"
          query  = "SOURCE '${data.terraform_remote_state.service.outputs.log_group_name}' | filter @message not like \"/health\" | fields @timestamp, @message | sort @timestamp desc | limit 20"
        }
      },
    ]
  })
}
