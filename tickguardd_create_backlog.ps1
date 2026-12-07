# Tickguardd GitHub backlog automation
# Prerequisites: GitHub CLI (gh), authenticated with repo and project scopes.
# Run from the cloned repository folder in PowerShell.

$ErrorActionPreference = 'Stop'
$Repo = 'Tickguardd/Tickguardd'
$ProjectOwner = 'Tickguardd'
$ProjectNumber = Read-Host 'Enter the GitHub Project number (from the project URL). Enter blank to skip adding issues to the project for now'

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'GitHub CLI (gh) is not installed. Install it from https://cli.github.com/ and reopen PowerShell.' }
gh auth status
if ($LASTEXITCODE -ne 0) { throw 'GitHub CLI is not authenticated. Run: gh auth login' }

$Labels = @(
    @{ Name = 'application-development'; Color = '1D76DB'; Description = 'Tickguardd engineering workstream' },
    @{ Name = 'infrastructure-as-code'; Color = '0E8A16'; Description = 'Tickguardd engineering workstream' },
    @{ Name = 'containerization-configuration'; Color = '5319E7'; Description = 'Tickguardd engineering workstream' },
    @{ Name = 'kubernetes-deployment'; Color = 'D93F0B'; Description = 'Tickguardd engineering workstream' },
    @{ Name = 'cicd-monitoring-reliability'; Color = 'FBCA04'; Description = 'Tickguardd engineering workstream' }
)
foreach ($label in $Labels) {
    gh label create $label.Name --repo $Repo --color $label.Color --description $label.Description --force
    if ($LASTEXITCODE -ne 0) { throw "Failed to create/update label $($label.Name)" }
}

$Tasks = @(
    @{ Id = 'APP-01'; Title = 'Define application requirements'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Document the simulated trading platform''s users, core workflows, functional requirements and non-functional requirements.'; Acceptance = 'Requirements are documented, reviewed by both engineers and stored in docs.' },
    @{ Id = 'APP-02'; Title = 'Design application architecture'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Define frontend, backend, database, API and event flows. Record key decisions and an architecture diagram.'; Acceptance = 'Architecture diagram and decision records are committed.' },
    @{ Id = 'APP-03'; Title = 'Set up React frontend'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Initialize the React application, development scripts, linting and environment configuration.'; Acceptance = 'Frontend starts locally and has a documented setup process.' },
    @{ Id = 'APP-04'; Title = 'Build trading dashboard'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Create a responsive dashboard showing simulated market data, account summary, order activity and system status.'; Acceptance = 'Dashboard renders data from backend APIs and handles loading and error states.' },
    @{ Id = 'APP-05'; Title = 'Build Python FastAPI backend'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Initialize FastAPI, API routing, configuration, validation and API documentation.'; Acceptance = 'Backend starts locally and exposes documented API endpoints.' },
    @{ Id = 'APP-06'; Title = 'Develop market data simulator'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Generate deterministic or configurable simulated market price updates for testing.'; Acceptance = 'Simulator produces documented sample data without connecting to real exchanges.' },
    @{ Id = 'APP-07'; Title = 'Implement simulated buy and sell orders'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Implement order validation and simulated order submission and execution workflows.'; Acceptance = 'Valid orders are accepted; invalid orders are rejected and recorded safely.' },
    @{ Id = 'APP-08'; Title = 'Implement portfolio management'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Track fictional cash balances, positions and portfolio valuation from simulated executions.'; Acceptance = 'Portfolio values update consistently from recorded simulated trades.' },
    @{ Id = 'APP-09'; Title = 'Configure PostgreSQL'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Define local PostgreSQL configuration, database connectivity and development database setup.'; Acceptance = 'Application connects to PostgreSQL using environment-based configuration.' },
    @{ Id = 'APP-10'; Title = 'Implement database migrations'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Introduce version-controlled database migrations and documented migration workflows.'; Acceptance = 'Migrations can be applied and rolled back in a disposable development database.' },
    @{ Id = 'APP-11'; Title = 'Implement API health checks'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Expose liveness and readiness endpoints and distinguish application health from dependency health.'; Acceptance = 'Health endpoints return appropriate status and are documented for orchestration.' },
    @{ Id = 'APP-12'; Title = 'Implement WebSocket market updates'; Workstream = 'Application Development'; Label = 'application-development'; Description = 'Provide a WebSocket endpoint for simulated market updates and handle disconnects and reconnects.'; Acceptance = 'Frontend can receive updates and recover from a disconnected session.' },
    @{ Id = 'INF-01'; Title = 'Design AWS infrastructure architecture'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Design the target AWS architecture, network boundaries, environments and service dependencies.'; Acceptance = 'Architecture diagram identifies AWS resources, trust boundaries and expected costs.' },
    @{ Id = 'INF-02'; Title = 'Set up Terraform project structure'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Create Terraform environment and module structure with documented naming conventions.'; Acceptance = 'Terraform files are organized and formatting and validation commands are documented.' },
    @{ Id = 'INF-03'; Title = 'Configure Terraform AWS provider'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Configure provider versions, region inputs and environment-specific provider settings.'; Acceptance = 'Provider configuration is reproducible and contains no embedded credentials.' },
    @{ Id = 'INF-04'; Title = 'Configure Floci AWS emulator'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Run Floci locally and document supported services, endpoints and limitations for this project.'; Acceptance = 'Floci starts locally and a supported AWS API can be queried successfully.' },
    @{ Id = 'INF-05'; Title = 'Configure Terraform for Floci'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Configure a separate Terraform provider configuration for the local Floci endpoint.'; Acceptance = 'A small supported resource can be planned and applied locally without targeting real AWS.' },
    @{ Id = 'INF-06'; Title = 'Create reusable Terraform modules'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Create reusable, documented modules for selected infrastructure components.'; Acceptance = 'Modules expose inputs and outputs and pass Terraform validation.' },
    @{ Id = 'INF-07'; Title = 'Provision AWS VPC'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Define the VPC address range, DNS settings and required tags through Terraform.'; Acceptance = 'A reviewed Terraform plan describes the intended VPC without unexpected resources.' },
    @{ Id = 'INF-08'; Title = 'Create public and private subnets'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Design subnet allocation across availability zones and separate public and private workloads.'; Acceptance = 'Subnet plan documents CIDRs, availability zones and routing intent.' },
    @{ Id = 'INF-09'; Title = 'Configure Internet Gateway'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Define internet gateway attachment and intended public subnet connectivity.'; Acceptance = 'Only intended public routing uses the internet gateway.' },
    @{ Id = 'INF-10'; Title = 'Configure route tables'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Create and associate route tables for public and private subnet designs.'; Acceptance = 'Routes and associations match the approved network architecture.' },
    @{ Id = 'INF-11'; Title = 'Configure security groups'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Define least-privilege security group rules for application, cluster and database traffic.'; Acceptance = 'Ingress and egress rules are reviewed and avoid broad unnecessary exposure.' },
    @{ Id = 'INF-12'; Title = 'Configure IAM roles and policies'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Define least-privilege IAM roles and policies for deployment and runtime identities.'; Acceptance = 'No long-lived access keys are committed and permissions are scoped.' },
    @{ Id = 'INF-13'; Title = 'Provision Amazon ECR'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Create container registries and configure image retention and access controls.'; Acceptance = 'A test image can be pushed and pulled using scoped authentication.' },
    @{ Id = 'INF-14'; Title = 'Provision Amazon EKS'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Design and provision a managed Kubernetes cluster and node capacity in a controlled AWS environment.'; Acceptance = 'Cluster access, networking, IAM integration and estimated costs are documented.' },
    @{ Id = 'INF-15'; Title = 'Provision Amazon RDS'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Define a PostgreSQL RDS deployment with private networking, backup settings and restricted access.'; Acceptance = 'Database is not publicly accessible and credentials are managed outside source control.' },
    @{ Id = 'INF-16'; Title = 'Configure S3 storage'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Create required buckets with encryption, public access blocks and lifecycle policies where appropriate.'; Acceptance = 'Bucket security settings are validated and documented.' },
    @{ Id = 'INF-17'; Title = 'Configure Terraform remote state'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Configure encrypted remote state and supported state locking for real AWS environments.'; Acceptance = 'State is remote, access-controlled and excluded from Git.' },
    @{ Id = 'INF-18'; Title = 'Implement Terraform validation'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Automate formatting, initialization, validation and plan review for Terraform changes.'; Acceptance = 'Pull requests can run non-destructive Terraform checks.' },
    @{ Id = 'INF-19'; Title = 'Implement infrastructure security scanning'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Scan Terraform configuration for misconfiguration and risky permissions.'; Acceptance = 'Scanner runs in CI and findings are reviewed before deployment.' },
    @{ Id = 'INF-20'; Title = 'Document infrastructure destruction and recovery'; Workstream = 'Infrastructure as Code'; Label = 'infrastructure-as-code'; Description = 'Document safe teardown, state handling, recovery and protection of persistent data.'; Acceptance = 'Runbook includes approval checks and data-retention safeguards.' },
    @{ Id = 'CON-01'; Title = 'Create frontend Dockerfile'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Create a secure, efficient multi-stage frontend image.'; Acceptance = 'Image builds reproducibly and runs with minimal privileges.' },
    @{ Id = 'CON-02'; Title = 'Create backend Dockerfile'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Create a secure backend image with pinned dependencies and a non-root runtime.'; Acceptance = 'Image builds, starts and passes a container health check.' },
    @{ Id = 'CON-03'; Title = 'Configure Docker Compose'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Define local frontend, backend and database services and their dependencies.'; Acceptance = 'A documented command starts the local application stack.' },
    @{ Id = 'CON-04'; Title = 'Configure container networking'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Define service-to-service communication and avoid unnecessary published ports.'; Acceptance = 'Only required services and ports are exposed to the host.' },
    @{ Id = 'CON-05'; Title = 'Configure persistent database volumes'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Persist local PostgreSQL data using named volumes and document reset procedures.'; Acceptance = 'Database data survives container recreation and can be reset intentionally.' },
    @{ Id = 'CON-06'; Title = 'Implement container health checks'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Add health checks and appropriate startup dependencies for local containers.'; Acceptance = 'Unhealthy services are detectable and dependency startup is handled.' },
    @{ Id = 'CON-07'; Title = 'Create Ansible inventory'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Create environment-specific inventory patterns without committing secrets or private host data.'; Acceptance = 'Inventory structure is documented and sensitive values are externalized.' },
    @{ Id = 'CON-08'; Title = 'Develop Ansible playbooks'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Create idempotent playbooks for selected host configuration tasks.'; Acceptance = 'Playbooks pass syntax checks and repeated runs do not cause unintended changes.' },
    @{ Id = 'CON-09'; Title = 'Automate server configuration'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Automate configuration of a disposable test Linux host where required.'; Acceptance = 'Configuration is repeatable and validated on a test host.' },
    @{ Id = 'CON-10'; Title = 'Implement Docker image vulnerability scanning'; Workstream = 'Containerization and Configuration Management'; Label = 'containerization-configuration'; Description = 'Integrate image scanning and define a process for reviewing vulnerabilities.'; Acceptance = 'Images are scanned in CI and critical findings are handled according to policy.' },
    @{ Id = 'K8S-01'; Title = 'Install and configure Kind'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Create a repeatable local Kubernetes cluster using Kind.'; Acceptance = 'Both engineers can create the documented cluster locally.' },
    @{ Id = 'K8S-02'; Title = 'Understand Kubernetes architecture'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Document control plane, worker nodes, API server, scheduler and core controllers.'; Acceptance = 'Both engineers can explain the components and verify cluster health.' },
    @{ Id = 'K8S-03'; Title = 'Create Kubernetes namespaces'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Separate application and test workloads using namespaces.'; Acceptance = 'Workloads deploy into documented namespaces with appropriate boundaries.' },
    @{ Id = 'K8S-04'; Title = 'Create Kubernetes Deployments'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Define Deployments for frontend and backend workloads.'; Acceptance = 'Deployments support declarative updates and desired replica counts.' },
    @{ Id = 'K8S-05'; Title = 'Configure Kubernetes Services'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Configure internal service discovery and appropriate service types.'; Acceptance = 'Frontend and backend communicate through Kubernetes Services.' },
    @{ Id = 'K8S-06'; Title = 'Configure ConfigMaps'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Externalize non-sensitive application configuration from container images.'; Acceptance = 'Configuration can be changed without embedding it in images.' },
    @{ Id = 'K8S-07'; Title = 'Configure Secrets'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Define safe handling of development secrets and document production secret-management integration.'; Acceptance = 'No secrets are committed to Git and access is restricted.' },
    @{ Id = 'K8S-08'; Title = 'Configure Ingress'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Route HTTP traffic to application services using a suitable local ingress controller.'; Acceptance = 'Routes work locally and TLS considerations are documented.' },
    @{ Id = 'K8S-09'; Title = 'Implement readiness and liveness probes'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Configure probes that distinguish readiness from process liveness.'; Acceptance = 'Unready workloads are removed from service endpoints and unhealthy containers recover appropriately.' },
    @{ Id = 'K8S-10'; Title = 'Configure resource requests and limits'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Set measured CPU and memory requests and limits for workloads.'; Acceptance = 'Resource settings are documented and tested under load.' },
    @{ Id = 'K8S-11'; Title = 'Configure Horizontal Pod Autoscaler'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Configure workload scaling using supported metrics and a metrics provider.'; Acceptance = 'Scaling behaviour is demonstrated and limits are documented.' },
    @{ Id = 'K8S-12'; Title = 'Create Helm charts'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Package application Kubernetes resources as configurable Helm charts.'; Acceptance = 'Charts render locally and values are documented.' },
    @{ Id = 'K8S-13'; Title = 'Deploy application to Amazon EKS'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Deploy the tested application to a temporary AWS EKS environment.'; Acceptance = 'Deployment is validated and teardown steps are recorded.' },
    @{ Id = 'K8S-14'; Title = 'Test pod failure and recovery'; Workstream = 'Kubernetes and Deployment'; Label = 'kubernetes-deployment'; Description = 'Terminate a disposable application pod and observe rescheduling and service recovery.'; Acceptance = 'Failure, recovery time and relevant events are captured.' },
    @{ Id = 'REL-01'; Title = 'Configure GitHub Actions'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Create workflow conventions and least-privilege workflow permissions.'; Acceptance = 'Workflows run on pull requests and use minimal permissions.' },
    @{ Id = 'REL-02'; Title = 'Automate application testing'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Run frontend, backend and integration tests in CI.'; Acceptance = 'Pull requests receive test results and failures block the intended workflow.' },
    @{ Id = 'REL-03'; Title = 'Automate Docker image builds'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Build versioned application images in GitHub Actions.'; Acceptance = 'Images build reproducibly and are tagged with traceable identifiers.' },
    @{ Id = 'REL-04'; Title = 'Push images to Amazon ECR'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Authenticate CI to AWS using GitHub Actions OIDC and push images to ECR.'; Acceptance = 'No long-lived AWS access keys are stored in GitHub secrets.' },
    @{ Id = 'REL-05'; Title = 'Automate Kubernetes deployments'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Create a controlled deployment workflow for the target Kubernetes environment.'; Acceptance = 'Deployment is traceable, permission-scoped and requires appropriate approvals.' },
    @{ Id = 'REL-06'; Title = 'Implement deployment rollback'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Document and test rollback to a previously known-good application version.'; Acceptance = 'A failed release can be rolled back and verified.' },
    @{ Id = 'REL-07'; Title = 'Install Prometheus'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Deploy Prometheus in the local Kubernetes environment and configure scrape targets.'; Acceptance = 'Application and cluster metrics are collected successfully.' },
    @{ Id = 'REL-08'; Title = 'Configure Grafana dashboards'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Create dashboards for request rate, latency, errors, saturation and workload health.'; Acceptance = 'Dashboards display verified metrics with documented queries.' },
    @{ Id = 'REL-09'; Title = 'Configure CloudWatch logging'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Configure log collection for the AWS demonstration environment where applicable.'; Acceptance = 'Relevant logs can be queried and retention settings are documented.' },
    @{ Id = 'REL-10'; Title = 'Implement API latency monitoring'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Expose request latency histograms and monitor p50, p95 and p99 behaviour.'; Acceptance = 'Latency metrics are visible and can be correlated with load tests.' },
    @{ Id = 'REL-11'; Title = 'Configure alerting'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Define actionable alerts for availability, error rates, latency and resource saturation.'; Acceptance = 'Test alerts reach the configured development notification destination.' },
    @{ Id = 'REL-12'; Title = 'Implement load testing with k6'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Create repeatable load tests with defined traffic profiles and thresholds.'; Acceptance = 'Test results include throughput, latency percentiles and error rates.' },
    @{ Id = 'REL-13'; Title = 'Implement chaos engineering'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Create controlled fault-injection exercises in an isolated development environment.'; Acceptance = 'Experiments have safeguards, hypotheses, abort conditions and recorded outcomes.' },
    @{ Id = 'REL-14'; Title = 'Simulate CPU and memory failures'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Apply controlled CPU and memory stress to disposable workloads.'; Acceptance = 'Monitoring detects the stress and recovery behaviour is documented.' },
    @{ Id = 'REL-15'; Title = 'Simulate network interruptions'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Use a controlled tool such as Toxiproxy to introduce latency or connection failures.'; Acceptance = 'Network faults are isolated, measurable and reversible.' },
    @{ Id = 'REL-16'; Title = 'Document incident response'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Create incident severity, communication, mitigation and escalation procedures.'; Acceptance = 'A practical incident response runbook is reviewed by both engineers.' },
    @{ Id = 'REL-17'; Title = 'Conduct root cause analysis exercises'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Run simulated incidents and document evidence, contributing factors and corrective actions.'; Acceptance = 'Each exercise produces a blameless incident report and follow-up actions.' },
    @{ Id = 'REL-18'; Title = 'Document disaster recovery procedures'; Workstream = 'CI/CD, Monitoring and Reliability'; Label = 'cicd-monitoring-reliability'; Description = 'Define backup, restore, recovery objectives and recovery validation for project data and services.'; Acceptance = 'A recovery exercise is performed and results are documented.' }
)

# Read existing issues once so rerunning the script does not create duplicate titles.
$ExistingIssues = gh issue list --repo $Repo --state all --limit 500 --json title,url | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Could not retrieve existing issues.' }
$ExistingTitles = @{}
foreach ($issue in $ExistingIssues) { $ExistingTitles[$issue.title] = $issue.url }

$Created = 0; $Skipped = 0
foreach ($task in $Tasks) {
    $issueTitle = "[$($task.Id)] $($task.Title)"
    if ($ExistingTitles.ContainsKey($issueTitle)) {
        Write-Host "SKIP existing: $issueTitle" -ForegroundColor Yellow
        $issueUrl = $ExistingTitles[$issueTitle]
        $Skipped++
    } else {
        $body = @"
## Workstream
$($task.Workstream)

## Description
$($task.Description)

## Acceptance criteria
- [ ] $($task.Acceptance)

## Engineering notes
- [ ] Implementation approach documented where appropriate
- [ ] Tests or validation evidence attached
- [ ] Security and operational implications reviewed
"@
        $issueUrl = gh issue create --repo $Repo --title $issueTitle --body $body --label $task.Label
        if ($LASTEXITCODE -ne 0 -or -not $issueUrl) { throw "Failed to create issue: $issueTitle" }
        $ExistingTitles[$issueTitle] = $issueUrl.Trim()
        $Created++
        Write-Host "CREATED: $issueTitle" -ForegroundColor Green
    }
    if (-not [string]::IsNullOrWhiteSpace($ProjectNumber)) {
        gh project item-add $ProjectNumber --owner $ProjectOwner --url $issueUrl.Trim()
        if ($LASTEXITCODE -ne 0) { Write-Warning "Could not add $issueTitle to the project. You can add it later; issue creation succeeded." }
    }
}

Write-Host "Completed. Created: $Created; skipped existing: $Skipped" -ForegroundColor Cyan
Write-Host "Repository: https://github.com/$Repo/issues"
if (-not [string]::IsNullOrWhiteSpace($ProjectNumber)) { Write-Host "Project: https://github.com/orgs/$ProjectOwner/projects/$ProjectNumber" }