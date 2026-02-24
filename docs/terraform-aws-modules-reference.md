# Terraform AWS Modules — Complete Reference Guide

> **Source**: [github.com/terraform-aws-modules](https://github.com/terraform-aws-modules)
> **Total Repositories**: 61 | **AWS Resource Modules**: ~55 | **Total Submodules**: ~99

This document provides a comprehensive reference of every module and submodule in the `terraform-aws-modules` GitHub organization, including what AWS resources each deploys and how root modules relate to their submodules.

---

## Table of Contents

1. [VPC](#1-terraform-aws-vpc)
2. [IAM](#2-terraform-aws-iam)
3. [EKS](#3-terraform-aws-eks)
4. [RDS](#4-terraform-aws-rds)
5. [RDS Aurora](#5-terraform-aws-rds-aurora)
6. [RDS Proxy](#6-terraform-aws-rds-proxy)
7. [Lambda](#7-terraform-aws-lambda)
8. [API Gateway v2](#8-terraform-aws-apigateway-v2)
9. [S3 Bucket](#9-terraform-aws-s3-bucket)
10. [S3 Object](#10-terraform-aws-s3-object)
11. [CloudFront](#11-terraform-aws-cloudfront)
12. [CloudWatch](#12-terraform-aws-cloudwatch)
13. [ECS](#13-terraform-aws-ecs)
14. [ECR](#14-terraform-aws-ecr)
15. [ALB / NLB](#15-terraform-aws-alb)
16. [ELB (Classic)](#16-terraform-aws-elb)
17. [EC2 Instance](#17-terraform-aws-ec2-instance)
18. [Autoscaling](#18-terraform-aws-autoscaling)
19. [Security Group](#19-terraform-aws-security-group)
20. [Route53](#20-terraform-aws-route53)
21. [ACM](#21-terraform-aws-acm)
22. [SNS](#22-terraform-aws-sns)
23. [SQS](#23-terraform-aws-sqs)
24. [DynamoDB](#24-terraform-aws-dynamodb-table)
25. [ElastiCache](#25-terraform-aws-elasticache)
26. [EFS](#26-terraform-aws-efs)
27. [KMS](#27-terraform-aws-kms)
28. [Secrets Manager](#28-terraform-aws-secrets-manager)
29. [SSM Parameter](#29-terraform-aws-ssm-parameter)
30. [Transit Gateway](#30-terraform-aws-transit-gateway)
31. [VPN Gateway](#31-terraform-aws-vpn-gateway)
32. [Customer Gateway](#32-terraform-aws-customer-gateway)
33. [EventBridge](#33-terraform-aws-eventbridge)
34. [Step Functions](#34-terraform-aws-step-functions)
35. [Batch](#35-terraform-aws-batch)
36. [EMR](#36-terraform-aws-emr)
37. [Redshift](#37-terraform-aws-redshift)
38. [OpenSearch](#38-terraform-aws-opensearch)
39. [MSK Kafka](#39-terraform-aws-msk-kafka-cluster)
40. [MemoryDB](#40-terraform-aws-memory-db)
41. [FSx](#41-terraform-aws-fsx)
42. [DMS](#42-terraform-aws-dms)
43. [Managed Prometheus](#43-terraform-aws-managed-service-prometheus)
44. [Managed Grafana](#44-terraform-aws-managed-service-grafana)
45. [AppSync](#45-terraform-aws-appsync)
46. [AppConfig](#46-terraform-aws-appconfig)
47. [App Runner](#47-terraform-aws-app-runner)
48. [Global Accelerator](#48-terraform-aws-global-accelerator)
49. [Network Firewall](#49-terraform-aws-network-firewall)
50. [Key Pair](#50-terraform-aws-key-pair)
51. [EKS Pod Identity](#51-terraform-aws-eks-pod-identity)
52. [Notify Slack](#52-terraform-aws-notify-slack)
53. [Atlantis](#53-terraform-aws-atlantis)

---

## Modules with Submodules (Detailed)

---

### 1. terraform-aws-vpc

**Purpose**: Creates a complete VPC infrastructure including subnets, route tables, NAT gateways, and networking primitives.

**Root Module Resources Deployed**:
| Resource | Description |
|----------|-------------|
| `aws_vpc` | The VPC itself |
| `aws_subnet` | Public, private, intra, database, elasticache, redshift, outpost subnets |
| `aws_internet_gateway` | Internet Gateway for public access |
| `aws_nat_gateway` | NAT Gateway(s) for private subnet outbound |
| `aws_eip` | Elastic IPs for NAT Gateways |
| `aws_route_table` | Route tables for each subnet type |
| `aws_route` | Routes (internet, NAT, IPv6 egress) |
| `aws_route_table_association` | Associates subnets to route tables |
| `aws_network_acl` | Network ACLs per subnet type |
| `aws_network_acl_rule` | ACL ingress/egress rules |
| `aws_default_security_group` | Default security group management |
| `aws_default_network_acl` | Default NACL management |
| `aws_default_route_table` | Default route table management |
| `aws_db_subnet_group` | DB subnet group for RDS |
| `aws_elasticache_subnet_group` | Subnet group for ElastiCache |
| `aws_redshift_subnet_group` | Subnet group for Redshift |
| `aws_flow_log` | VPC Flow Logs |
| `aws_cloudwatch_log_group` | Log group for flow logs |
| `aws_iam_role` | IAM role for flow logs |
| `aws_egress_only_internet_gateway` | IPv6 egress-only gateway |

#### Submodules

| Submodule         | Purpose                               | Resources Deployed                                                                                       |
| ----------------- | ------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| **flow-log**      | Standalone VPC Flow Log configuration | `aws_flow_log`, `aws_cloudwatch_log_group`, `aws_iam_role`, `aws_iam_policy`, `aws_s3_bucket` (optional) |
| **vpc-endpoints** | VPC Interface & Gateway endpoints     | `aws_vpc_endpoint`, `aws_security_group` (for interface endpoints)                                       |

**Relationship**: The root module creates the full VPC stack. Submodules offer standalone deployment of flow logs and VPC endpoints when you need them independent of the root module.

---

### 2. terraform-aws-iam

**Purpose**: Umbrella module for all IAM resource types. The root module itself is a wrapper — all functionality lives in the submodules.

#### Submodules

| Submodule                         | Purpose                                   | Resources Deployed                                                                                                          |
| --------------------------------- | ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| **iam-account**                   | Account-level password policy             | `aws_iam_account_password_policy`, `aws_iam_account_alias`                                                                  |
| **iam-group**                     | IAM groups with policies                  | `aws_iam_group`, `aws_iam_group_membership`, `aws_iam_group_policy_attachment`, `aws_iam_group_policy`                      |
| **iam-oidc-provider**             | OpenID Connect providers (GitHub, GitLab) | `aws_iam_openid_connect_provider`                                                                                           |
| **iam-policy**                    | Custom IAM policies                       | `aws_iam_policy`                                                                                                            |
| **iam-read-only-policy**          | Read-only policies for specific services  | `aws_iam_policy` (auto-generated read-only statements)                                                                      |
| **iam-role**                      | IAM roles with trust policies             | `aws_iam_role`, `aws_iam_instance_profile`, `aws_iam_role_policy_attachment`, `aws_iam_role_policy`                         |
| **iam-role-for-service-accounts** | EKS IRSA roles with pre-built policies    | `aws_iam_role`, `aws_iam_role_policy_attachment`, `aws_iam_policy` (for VPC CNI, EBS CSI, etc.)                             |
| **iam-user**                      | IAM users                                 | `aws_iam_user`, `aws_iam_user_login_profile`, `aws_iam_access_key`, `aws_iam_user_ssh_key`, `aws_iam_user_group_membership` |

**Relationship**: Each submodule is independently callable. You source them individually via `terraform-aws-modules/iam/aws//modules/<submodule>`. The root module doesn't deploy anything itself.

---

### 3. terraform-aws-eks

**Purpose**: Creates an Amazon EKS cluster with all supporting infrastructure.

**Root Module Resources Deployed**:
| Resource | Description |
|----------|-------------|
| `aws_eks_cluster` | The EKS cluster |
| `aws_eks_addon` | EKS add-ons (CoreDNS, kube-proxy, vpc-cni) |
| `aws_eks_access_entry` | Cluster access entries |
| `aws_eks_access_policy_association` | Access policy associations |
| `aws_eks_identity_provider_config` | OIDC identity provider config |
| `aws_iam_role` | Cluster IAM role + EKS Auto role |
| `aws_iam_policy` | Encryption & CNI policies |
| `aws_iam_openid_connect_provider` | OIDC provider for IRSA |
| `aws_security_group` | Cluster & node security groups |
| `aws_security_group_rule` | SG rules for cluster/node communication |
| `aws_cloudwatch_log_group` | Control plane logging |

#### Submodules

| Submodule                   | Purpose                          | Resources Deployed                                                                                                                                        |
| --------------------------- | -------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **eks-managed-node-group**  | EKS managed node groups          | `aws_eks_node_group`, `aws_launch_template`, `aws_iam_role`, `aws_iam_role_policy_attachment`                                                             |
| **self-managed-node-group** | Self-managed (ASG) node groups   | `aws_autoscaling_group`, `aws_launch_template`, `aws_iam_role`, `aws_iam_instance_profile`, `aws_autoscaling_schedule`                                    |
| **fargate-profile**         | EKS Fargate profiles             | `aws_eks_fargate_profile`, `aws_iam_role`, `aws_iam_role_policy_attachment`                                                                               |
| **karpenter**               | Karpenter autoscaler integration | `aws_iam_role` (node & controller), `aws_iam_policy`, `aws_sqs_queue`, `aws_cloudwatch_event_rule`, `aws_cloudwatch_event_target`, `aws_eks_access_entry` |
| **\_user_data**             | User data script generation      | No resources (generates templates only)                                                                                                                   |
| **capability**              | EKS Auto Mode capabilities       | `aws_eks_auto_mode_config_resource`                                                                                                                       |
| **hybrid-node-role**        | IAM role for hybrid nodes        | `aws_iam_role`, `aws_iam_role_policy_attachment`                                                                                                          |

**Relationship**: The root module creates the cluster and optionally invokes the managed/self-managed node group and Fargate submodules. Karpenter is used independently for advanced autoscaling.

---

### 4. terraform-aws-rds

**Purpose**: Creates an RDS database instance with all supporting configuration.

**Root Module Resources**: The root module is a wrapper that calls all submodules together.

#### Submodules

| Submodule                                     | Purpose                                   | Resources Deployed                              |
| --------------------------------------------- | ----------------------------------------- | ----------------------------------------------- |
| **db_instance**                               | Core RDS instance                         | `aws_db_instance`                               |
| **db_subnet_group**                           | Database subnet group                     | `aws_db_subnet_group`                           |
| **db_parameter_group**                        | Parameter group for DB config             | `aws_db_parameter_group`                        |
| **db_option_group**                           | Option group (Oracle/SQL Server features) | `aws_db_option_group`                           |
| **db_instance_role_association**              | Associate IAM roles to instance           | `aws_db_instance_role_association`              |
| **db_instance_automated_backups_replication** | Cross-region backup replication           | `aws_db_instance_automated_backups_replication` |

**Relationship**: The root module is a **composition module** — it calls all submodules together. You can also source each submodule independently for granular control.

---

### 5. terraform-aws-rds-aurora

**Purpose**: Creates Aurora DB clusters (MySQL/PostgreSQL compatible).

**Root Module Resources Deployed**:
| Resource | Description |
|----------|-------------|
| `aws_rds_cluster` | Aurora cluster |
| `aws_rds_cluster_instance` | Aurora instances |
| `aws_rds_cluster_endpoint` | Custom cluster endpoints |
| `aws_db_subnet_group` | DB subnet group |
| `aws_db_parameter_group` | Instance parameter group |
| `aws_rds_cluster_parameter_group` | Cluster parameter group |
| `aws_rds_cluster_role_association` | IAM role association |
| `aws_appautoscaling_target` | Auto-scaling target |
| `aws_appautoscaling_policy` | Auto-scaling policy |
| `aws_security_group` | Cluster security group |
| `aws_security_group_rule` | SG ingress/egress rules |

#### Submodule

| Submodule | Purpose                       | Resources Deployed |
| --------- | ----------------------------- | ------------------ |
| **dsql**  | Aurora DSQL (distributed SQL) | `aws_dsql_cluster` |

---

### 6. terraform-aws-rds-proxy

**Purpose**: Creates RDS Proxy for connection pooling (great for Lambda → RDS).

**Resources Deployed**: `aws_db_proxy`, `aws_db_proxy_default_target_group`, `aws_db_proxy_target`, `aws_db_proxy_endpoint`, `aws_iam_role`, `aws_iam_role_policy`, `aws_cloudwatch_log_group`, `aws_security_group`

**No submodules** — standalone module.

---

### 7. terraform-aws-lambda

**Purpose**: Complete Lambda function lifecycle — build, package, deploy.

**Root Module Resources Deployed**:
| Resource | Description |
|----------|-------------|
| `aws_lambda_function` | Lambda function |
| `aws_lambda_layer_version` | Lambda layers |
| `aws_lambda_permission` | Invoke permissions (triggers) |
| `aws_lambda_event_source_mapping` | Event source mappings (SQS, DynamoDB, Kinesis) |
| `aws_lambda_function_url` | Function URL (HTTP endpoint) |
| `aws_lambda_function_event_invoke_config` | Async invocation config |
| `aws_lambda_provisioned_concurrency_config` | Provisioned concurrency |
| `aws_iam_role` | Execution role |
| `aws_iam_role_policy` | Policies for logs, VPC, tracing, async, DLQ |
| `aws_cloudwatch_log_group` | Function log group |
| `aws_s3_object` | Package upload to S3 |

#### Submodules

| Submodule        | Purpose                                                    | Resources Deployed                                                                                                                         |
| ---------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| **alias**        | Lambda function aliases                                    | `aws_lambda_alias`                                                                                                                         |
| **deploy**       | CodeDeploy-based deployments (canary, linear, all-at-once) | `aws_codedeploy_app`, `aws_codedeploy_deployment_group`, `aws_iam_role`, `aws_iam_policy`, `aws_cloudwatch_metric_alarm` (rollback alarms) |
| **docker-build** | Build & push Docker images to ECR                          | `docker_image`, `docker_registry_image`, `aws_ecr_repository` (data)                                                                       |

**Relationship**: Root module creates the function. Use `alias` + `deploy` together for controlled deployments with traffic shifting and automatic rollback.

---

### 8. terraform-aws-apigateway-v2

**Purpose**: Creates HTTP or WebSocket API Gateway.

**Resources Deployed**: `aws_apigatewayv2_api`, `aws_apigatewayv2_stage`, `aws_apigatewayv2_domain_name`, `aws_apigatewayv2_api_mapping`, `aws_apigatewayv2_route`, `aws_apigatewayv2_integration`, `aws_apigatewayv2_authorizer`, `aws_apigatewayv2_vpc_link`, `aws_cloudwatch_log_group`

**No submodules** — standalone module.

---

### 9. terraform-aws-s3-bucket

**Purpose**: Creates S3 buckets with full configuration.

**Root Module Resources Deployed**:
| Resource | Description |
|----------|-------------|
| `aws_s3_bucket` | The bucket |
| `aws_s3_bucket_versioning` | Versioning config |
| `aws_s3_bucket_server_side_encryption_configuration` | Encryption |
| `aws_s3_bucket_logging` | Access logging |
| `aws_s3_bucket_acl` | ACLs |
| `aws_s3_bucket_lifecycle_configuration` | Lifecycle rules |
| `aws_s3_bucket_cors_configuration` | CORS rules |
| `aws_s3_bucket_website_configuration` | Static website hosting |
| `aws_s3_bucket_policy` | Bucket policy |
| `aws_s3_bucket_public_access_block` | Public access block |
| `aws_s3_bucket_ownership_controls` | Object ownership |
| `aws_s3_bucket_intelligent_tiering_configuration` | Intelligent tiering |
| `aws_s3_bucket_metric` | Bucket metrics |
| `aws_s3_bucket_object_lock_configuration` | Object lock |
| `aws_s3_bucket_replication_configuration` | Cross-region replication |

#### Submodules

| Submodule                 | Purpose                           | Resources Deployed                                                                                    |
| ------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------- |
| **notification**          | S3 event notifications            | `aws_s3_bucket_notification`, `aws_sns_topic_policy`, `aws_sqs_queue_policy`, `aws_lambda_permission` |
| **object**                | Upload objects to S3              | `aws_s3_object`                                                                                       |
| **account-public-access** | Account-level public access block | `aws_s3_account_public_access_block`                                                                  |
| **table-bucket**          | S3 Table Buckets                  | `aws_s3tables_table_bucket`, `aws_s3tables_table_bucket_policy`                                       |

**Relationship**: Root creates the bucket. Submodules handle event notifications, object uploads, account-level settings, and the newer Table Bucket feature independently.

---

### 10. terraform-aws-s3-object

**Purpose**: Standalone module to manage S3 objects.

**Resources Deployed**: `aws_s3_object`

**No submodules** — standalone module.

---

### 11. terraform-aws-cloudfront

**Purpose**: Creates CloudFront distributions.

**Resources Deployed**: `aws_cloudfront_distribution`, `aws_cloudfront_origin_access_identity`, `aws_cloudfront_origin_access_control`, `aws_cloudfront_monitoring_subscription`

**No submodules** — standalone module.

---

### 12. terraform-aws-cloudwatch

**Purpose**: Umbrella module for all CloudWatch resource types. All functionality lives in the submodules.

#### Submodules

| Submodule                                | Purpose                                   | Resources Deployed                                                                   |
| ---------------------------------------- | ----------------------------------------- | ------------------------------------------------------------------------------------ |
| **log-group**                            | CloudWatch Log Groups                     | `aws_cloudwatch_log_group`                                                           |
| **log-stream**                           | Log Streams within a group                | `aws_cloudwatch_log_stream`                                                          |
| **log-metric-filter**                    | Extract metrics from log patterns         | `aws_cloudwatch_log_metric_filter`                                                   |
| **log-subscription-filter**              | Stream logs to Lambda/Kinesis/Firehose    | `aws_cloudwatch_log_subscription_filter`                                             |
| **log-data-protection-policy**           | PII/sensitive data masking                | `aws_cloudwatch_log_data_protection_policy`                                          |
| **log-account-policy**                   | Account-level log policies                | `aws_cloudwatch_log_account_policy`                                                  |
| **log-anomaly-detector**                 | ML-based anomaly detection on logs        | `aws_cloudwatch_log_anomaly_detector`                                                |
| **metric-alarm**                         | CloudWatch metric alarms                  | `aws_cloudwatch_metric_alarm`                                                        |
| **metric-alarms-by-multiple-dimensions** | Same alarm across multiple targets        | `aws_cloudwatch_metric_alarm` (per-dimension)                                        |
| **metric-stream**                        | Real-time metric streaming to S3/Firehose | `aws_cloudwatch_metric_stream`                                                       |
| **composite-alarm**                      | Combine multiple alarms                   | `aws_cloudwatch_composite_alarm`                                                     |
| **cis-alarms**                           | CIS Benchmark compliance alarms           | `aws_cloudwatch_log_metric_filter`, `aws_cloudwatch_metric_alarm` (14+ CIS controls) |
| **query-definition**                     | Logs Insights saved queries               | `aws_cloudwatch_query_definition`                                                    |

**Relationship**: Each submodule is independently callable. There is no root module that composes them — you source each individually based on need.

---

### 13. terraform-aws-ecs

**Purpose**: Creates ECS clusters and services.

**Root Module Resources**: The root is a composition module calling `cluster` and `service` submodules.

#### Submodules

| Submodule                | Purpose                        | Resources Deployed                                                                                                                                                                                                                                              |
| ------------------------ | ------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **cluster**              | ECS Cluster                    | `aws_ecs_cluster`, `aws_ecs_cluster_capacity_providers`, `aws_cloudwatch_log_group` (execute command logging)                                                                                                                                                   |
| **service**              | Full ECS service with task def | `aws_ecs_service`, `aws_ecs_task_definition`, `aws_ecs_task_set`, `aws_appautoscaling_target`, `aws_appautoscaling_policy`, `aws_appautoscaling_scheduled_action`, `aws_iam_role` (task/execution roles), `aws_security_group`, `aws_service_discovery_service` |
| **container-definition** | Container definition builder   | No resources (generates JSON for task definitions)                                                                                                                                                                                                              |
| **express-service**      | Simplified/opinionated service | Same as `service` with defaults pre-configured                                                                                                                                                                                                                  |

**Relationship**: `cluster` creates the cluster, `container-definition` builds the JSON, and `service` creates the ECS service with task definitions. The root module orchestrates all three.

---

### 14. terraform-aws-ecr

**Purpose**: Creates ECR repositories.

**Resources Deployed**: `aws_ecr_repository`, `aws_ecr_repository_policy`, `aws_ecr_lifecycle_policy`, `aws_ecr_registry_policy`, `aws_ecr_registry_scanning_configuration`, `aws_ecr_pull_through_cache_rule`, `aws_ecr_replication_configuration`

**No submodules** — standalone module.

---

### 15. terraform-aws-alb

**Purpose**: Creates Application Load Balancers (ALB) and Network Load Balancers (NLB).

**Resources Deployed**: `aws_lb`, `aws_lb_target_group`, `aws_lb_listener`, `aws_lb_listener_rule`, `aws_lb_listener_certificate`, `aws_security_group`, `aws_security_group_rule`, `aws_route53_record`, `aws_wafv2_web_acl_association`

**No submodules** — standalone module.

---

### 16. terraform-aws-elb

**Purpose**: Creates Classic Elastic Load Balancers.

**Resources Deployed**: `aws_elb`, `aws_elb_attachment`

**No submodules** — standalone module.

---

### 17. terraform-aws-ec2-instance

**Purpose**: Creates EC2 instances.

**Resources Deployed**: `aws_instance`, `aws_eip`, `aws_spot_instance_request`, `aws_iam_instance_profile`, `aws_iam_role`

**No submodules** — standalone module.

---

### 18. terraform-aws-autoscaling

**Purpose**: Creates Auto Scaling Groups with launch templates.

**Resources Deployed**: `aws_autoscaling_group`, `aws_launch_template`, `aws_autoscaling_schedule`, `aws_autoscaling_policy`, `aws_autoscaling_lifecycle_hook`, `aws_autoscaling_notification`, `aws_iam_instance_profile`, `aws_iam_role`

**No submodules** — standalone module.

---

### 19. terraform-aws-security-group

**Purpose**: Creates security groups with pre-built rules for common services.

**Root Module Resources**: `aws_security_group`, `aws_security_group_rule`

#### Submodules (48+ Pre-built Rule Sets)

Each submodule creates a security group with correct ingress ports for a specific service:

| Category           | Submodules                                                                                                                                  |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------- |
| **Web**            | `http-80`, `http-8080`, `https-443`, `https-8443`, `web`                                                                                    |
| **Databases**      | `mysql`, `postgresql`, `mssql`, `oracle-db`, `mongodb`, `cassandra`, `redis`, `memcached`, `redshift`                                       |
| **Search**         | `elasticsearch`, `opensearch`, `solr`                                                                                                       |
| **Messaging**      | `kafka`, `rabbitmq`, `activemq`                                                                                                             |
| **Monitoring**     | `grafana`, `prometheus`, `alertmanager`, `promtail`, `loki`, `zabbix`, `graphite-statsd`, `kibana`, `logstash`, `splunk`, `zipkin`, `wazuh` |
| **Infrastructure** | `consul`, `vault`, `nomad`, `etcd`, `zookeeper`, `puppet`, `docker-swarm`, `kubernetes-api`                                                 |
| **Protocols**      | `ssh`, `rdp`, `nfs`, `ldap`, `ldaps`, `ntp`, `smtp`, `smtps`, `smtp-submission`, `ipsec-500`, `ipsec-4500`, `openvpn`, `winrm`              |
| **Other**          | `dax-cluster`, `storm`, `squid`, `carbon-relay-ng`, `minio`                                                                                 |

**Relationship**: Each submodule is a self-contained security group for one service. They all follow the same interface but differ in the ports/protocols pre-configured.

---

### 20. terraform-aws-route53

**Purpose**: Manages Route53 hosted zones and records.

**Root Module Resources**: `aws_route53_zone`, `aws_route53_record`

#### Submodules

| Submodule                        | Purpose                    | Resources Deployed                                                                                                                                                                    |
| -------------------------------- | -------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **delegation-sets**              | Reusable delegation sets   | `aws_route53_delegation_set`                                                                                                                                                          |
| **resolver-endpoint**            | Route53 Resolver endpoints | `aws_route53_resolver_endpoint`, `aws_security_group`                                                                                                                                 |
| **resolver-firewall-rule-group** | DNS Firewall rule groups   | `aws_route53_resolver_firewall_rule_group`, `aws_route53_resolver_firewall_rule`, `aws_route53_resolver_firewall_domain_list`, `aws_route53_resolver_firewall_rule_group_association` |

**Relationship**: Root module handles zones and records. Submodules manage Route53 Resolver (hybrid DNS) and DNS Firewall for security.

---

## Standalone Modules (No Submodules)

The following modules are self-contained with no `modules/` directory:

### 21. terraform-aws-acm

**Resources**: `aws_acm_certificate`, `aws_acm_certificate_validation`, `aws_route53_record` (DNS validation)

### 22. terraform-aws-sns

**Resources**: `aws_sns_topic`, `aws_sns_topic_subscription`, `aws_sns_topic_policy`, `aws_sns_sms_preferences`

### 23. terraform-aws-sqs

**Resources**: `aws_sqs_queue`, `aws_sqs_queue_policy`, `aws_sqs_queue_redrive_allow_policy`

### 24. terraform-aws-dynamodb-table

**Resources**: `aws_dynamodb_table`, `aws_dynamodb_table_item`, `aws_appautoscaling_target`, `aws_appautoscaling_policy`

### 25. terraform-aws-elasticache

**Resources**: `aws_elasticache_replication_group`, `aws_elasticache_cluster`, `aws_elasticache_parameter_group`, `aws_elasticache_subnet_group`, `aws_security_group`, `aws_cloudwatch_log_group`

### 26. terraform-aws-efs

**Resources**: `aws_efs_file_system`, `aws_efs_mount_target`, `aws_efs_access_point`, `aws_efs_file_system_policy`, `aws_efs_backup_policy`, `aws_efs_replication_configuration`, `aws_security_group`

### 27. terraform-aws-kms

**Resources**: `aws_kms_key`, `aws_kms_alias`, `aws_kms_key_policy`, `aws_kms_grant`, `aws_kms_replica_key`, `aws_kms_replica_external_key`

### 28. terraform-aws-secrets-manager

**Resources**: `aws_secretsmanager_secret`, `aws_secretsmanager_secret_version`, `aws_secretsmanager_secret_policy`, `aws_secretsmanager_secret_rotation`

### 29. terraform-aws-ssm-parameter

**Resources**: `aws_ssm_parameter`

### 30. terraform-aws-transit-gateway

**Resources**: `aws_ec2_transit_gateway`, `aws_ec2_transit_gateway_vpc_attachment`, `aws_ec2_transit_gateway_route_table`, `aws_ec2_transit_gateway_route`, `aws_ec2_transit_gateway_route_table_association`, `aws_ec2_transit_gateway_route_table_propagation`, `aws_ram_resource_share`

### 31. terraform-aws-vpn-gateway

**Resources**: `aws_vpn_gateway`, `aws_vpn_gateway_attachment`, `aws_vpn_connection`, `aws_vpn_connection_route`

### 32. terraform-aws-customer-gateway

**Resources**: `aws_customer_gateway`

### 33. terraform-aws-eventbridge

**Resources**: `aws_cloudwatch_event_bus`, `aws_cloudwatch_event_rule`, `aws_cloudwatch_event_target`, `aws_cloudwatch_event_permission`, `aws_cloudwatch_event_archive`, `aws_cloudwatch_event_connection`, `aws_cloudwatch_event_api_destination`, `aws_schemas_registry`, `aws_schemas_schema`, `aws_pipes_pipe`

### 34. terraform-aws-step-functions

**Resources**: `aws_sfn_state_machine`, `aws_iam_role`, `aws_iam_role_policy_attachment`, `aws_cloudwatch_log_group`

### 35. terraform-aws-batch

**Resources**: `aws_batch_compute_environment`, `aws_batch_job_queue`, `aws_batch_scheduling_policy`, `aws_batch_job_definition`, `aws_iam_role`, `aws_iam_instance_profile`, `aws_security_group`, `aws_launch_template`, `aws_placement_group`

### 36. terraform-aws-emr

**Resources**: `aws_emr_cluster`, `aws_emr_managed_scaling_policy`, `aws_emr_instance_group`, `aws_emr_instance_fleet`, `aws_emr_studio`, `aws_emr_studio_session_mapping`, `aws_emr_serverless_application`, `aws_iam_role`, `aws_security_group`

### 37. terraform-aws-redshift

**Resources**: `aws_redshift_cluster`, `aws_redshift_subnet_group`, `aws_redshift_parameter_group`, `aws_redshift_scheduled_action`, `aws_redshift_usage_limit`, `aws_redshift_authentication_profile`, `aws_redshift_endpoint_access`, `aws_security_group`

### 38. terraform-aws-opensearch

**Resources**: `aws_opensearch_domain`, `aws_opensearch_domain_policy`, `aws_opensearch_domain_saml_options`, `aws_cloudwatch_log_group`, `aws_cloudwatch_log_resource_policy`, `aws_security_group`

### 39. terraform-aws-msk-kafka-cluster

**Resources**: `aws_msk_cluster`, `aws_msk_configuration`, `aws_msk_scram_secret_association`, `aws_appautoscaling_target`, `aws_appautoscaling_policy`, `aws_cloudwatch_log_group`, `aws_security_group`

### 40. terraform-aws-memory-db

**Resources**: `aws_memorydb_cluster`, `aws_memorydb_subnet_group`, `aws_memorydb_parameter_group`, `aws_memorydb_user`, `aws_memorydb_acl`

### 41. terraform-aws-fsx

**Resources**: `aws_fsx_lustre_file_system`, `aws_fsx_ontap_file_system`, `aws_fsx_ontap_storage_virtual_machine`, `aws_fsx_ontap_volume`, `aws_fsx_openzfs_file_system`, `aws_fsx_openzfs_volume`, `aws_fsx_windows_file_system`, `aws_security_group`

### 42. terraform-aws-dms

**Resources**: `aws_dms_replication_instance`, `aws_dms_replication_subnet_group`, `aws_dms_endpoint`, `aws_dms_replication_task`, `aws_dms_event_subscription`, `aws_dms_certificate`, `aws_iam_role`, `aws_security_group`

### 43. terraform-aws-managed-service-prometheus

**Resources**: `aws_prometheus_workspace`, `aws_prometheus_alert_manager_definition`, `aws_prometheus_rule_group_namespace`

### 44. terraform-aws-managed-service-grafana

**Resources**: `aws_grafana_workspace`, `aws_grafana_role_association`, `aws_grafana_workspace_api_key`, `aws_grafana_workspace_saml_configuration`, `aws_iam_role`, `aws_security_group`

### 45. terraform-aws-appsync

**Resources**: `aws_appsync_graphql_api`, `aws_appsync_api_key`, `aws_appsync_datasource`, `aws_appsync_resolver`, `aws_appsync_function`, `aws_appsync_domain_name`, `aws_appsync_domain_name_api_association`, `aws_iam_role`

### 46. terraform-aws-appconfig

**Resources**: `aws_appconfig_application`, `aws_appconfig_environment`, `aws_appconfig_configuration_profile`, `aws_appconfig_hosted_configuration_version`, `aws_appconfig_deployment_strategy`, `aws_appconfig_deployment`, `aws_appconfig_extension`, `aws_appconfig_extension_association`

### 47. terraform-aws-app-runner

**Resources**: `aws_apprunner_service`, `aws_apprunner_auto_scaling_configuration_version`, `aws_apprunner_custom_domain_association`, `aws_apprunner_connection`, `aws_apprunner_observability_configuration`, `aws_apprunner_vpc_connector`, `aws_apprunner_vpc_ingress_connection`, `aws_iam_role`

### 48. terraform-aws-global-accelerator

**Resources**: `aws_globalaccelerator_accelerator`, `aws_globalaccelerator_listener`, `aws_globalaccelerator_endpoint_group`

### 49. terraform-aws-network-firewall

**Resources**: `aws_networkfirewall_firewall`, `aws_networkfirewall_firewall_policy`, `aws_networkfirewall_rule_group`, `aws_networkfirewall_logging_configuration`, `aws_cloudwatch_log_group`

### 50. terraform-aws-key-pair

**Resources**: `aws_key_pair`

### 51. terraform-aws-eks-pod-identity

**Resources**: `aws_eks_pod_identity_association`, `aws_iam_role`, `aws_iam_policy`

### 52. terraform-aws-notify-slack

**Resources**: `aws_lambda_function`, `aws_sns_topic_subscription`, `aws_iam_role`, `aws_cloudwatch_log_group`

### 53. terraform-aws-atlantis

**Resources**: ECS Fargate service (Atlantis), ALB, Route53 record, ACM cert, VPC, security groups, CloudWatch log group

---

## Module Relationship Patterns

### Pattern 1: Composition Root (e.g., RDS, ECS)

```
Root Module (wrapper)
  ├── Calls submodule A
  ├── Calls submodule B
  └── Calls submodule C
```

The root module orchestrates all submodules. You can use the root for convenience or individual submodules for granularity.

### Pattern 2: Umbrella Module (e.g., IAM, CloudWatch)

```
Root Module (no resources)
  └── All functionality in submodules:
      ├── Submodule A (independent)
      ├── Submodule B (independent)
      └── Submodule C (independent)
```

Each submodule is completely independent. Source them directly via `//modules/<submodule>`.

### Pattern 3: Root + Extension Submodules (e.g., VPC, Lambda, Route53)

```
Root Module (deploys main resources)
  └── Submodules extend functionality:
      ├── Submodule A (optional enhancement)
      └── Submodule B (optional enhancement)
```

Root creates the core. Submodules add optional features like VPC endpoints, Lambda aliases, or DNS resolver.

### Pattern 4: Standalone Module (e.g., CloudFront, ACM, SNS, SQS)

```
Single Module (all resources)
```

No submodules. Everything is in one flat module.

---

## Common Architecture Patterns

### Web Application Stack

```
VPC → ALB → ECS (or Lambda) → RDS
       ↓
   CloudFront → S3 (static assets)
       ↓
   Route53 → ACM (SSL)
```

### Serverless Stack

```
API Gateway v2 → Lambda → RDS Proxy → RDS
                    ↓
               DynamoDB / S3
                    ↓
         CloudWatch (logs + alarms) → SNS (alerts)
```

### Container Platform

```
VPC → EKS → ECR (images)
       ↓
   ALB (ingress) → Route53 + ACM
       ↓
   Karpenter (autoscaling)
       ↓
   CloudWatch + Managed Prometheus + Managed Grafana
```
