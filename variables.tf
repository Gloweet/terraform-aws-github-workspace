variable "standalone" {
  type    = bool
  default = false
}
variable "github_token" {
  type      = string
  sensitive = true
}
variable "github_organization" {
  type = string
}
# variable "github_app_id" {
#   type      = string
#   sensitive = true
# }
# variable "github_app_installation_id" {
#   type      = string
#   sensitive = true
# }
# variable "github_app_pem_file" {
#   type      = string
#   sensitive = true
# }

variable "composite_action_repos" {
  type = object({
    checkout        = optional(string, "gh-actions-checkout@v4")
    aws_auth        = optional(string, "aws-auth@main")
    setup_terraform = optional(string, "gh-actions-terraform@v1")
    terraform_init  = optional(string, "terraform-init@main")
    terraform_plan  = optional(string, "terraform-plan@main")
    terraform_apply = optional(string, "terraform-apply@main")
    gh_auth         = optional(string, "gh-auth@main")
    s3_cleanup      = optional(string, "s3-cleanup@main")
  })
  default = {}
  validation {
    condition     = length(var.composite_action_repos) >= 0
    error_message = "Repos map must not be empty."
  }
}

# Variable definition for environments
variable "environments" {
  default = []
  type = list(object({
    # Name of the environment
    name                = string
    prevent_self_review = optional(bool, false)  # Flag to prevent self review
    wait_timer          = optional(number, null) # Wait timer for review
    # Reviewers configuration
    can_admins_bypass = optional(bool, true) # Flag to allow admins to bypass
    # Runner labels used for `runs-on`: either a single label ("ubuntu-latest") or a
    # list (["self-hosted", "linux", "x64"]).
    runner_group = optional(any, "self-hosted")
    reviewers = optional(object({
      users             = optional(list(string), []) # List of user reviewers
      teams             = optional(list(string), []) # List of team reviewers
      enforce_reviewers = optional(bool, false)      # Flag to enforce reviewers
      }), {
      users = []
      teams = []
    })
    cache_bucket = string
    # Deployment branch policy configuration
    deployment_branch_policy = optional(object({
      branch                   = optional(string)      # Branch name
      branch_pattern           = optional(string)      # Branch pattern
      create_branch            = optional(bool, false) # Flag to create branch
      create_branch_protection = optional(bool, true)  # Flag to create branch protection
      protected_branches       = optional(bool, true)  # Flag to protect branches
      custom_branch_policies   = optional(bool, false) # Flag to enable custom branch policies
      enforce_admins           = optional(bool, false) # Flag to enforce admin rules
      restrict_branches        = optional(bool, true)  # Flag to create policy
      required_status_checks = optional(object({
        strict   = optional(bool, true) # Flag to enforce strict status checks
        contexts = list(string)         # List of status check contexts
        }), {
        strict   = false
        contexts = []
      })
      required_pull_request_reviews = optional(object({
        dismiss_stale_reviews           = optional(bool, true) # Flag to dismiss stale reviews
        require_code_owner_reviews      = optional(bool, true) # Flag to require code owner reviews
        required_approving_review_count = optional(number, 1)  # Number of required approving reviews
        }), {
        dismiss_stale_reviews           = true
        require_code_owner_reviews      = true
        required_approving_review_count = 1
      })
      }), {
      branch                 = "main"
      create_branch          = false
      protected_branches     = true
      custom_branch_policies = false
    })

    # State configuration for Terraform
    state_config = optional(object({
      bucket         = optional(string)      # S3 bucket name
      key_prefix     = optional(string)      # Key prefix for the state file
      region         = optional(string)      # AWS region
      dynamodb_table = optional(string)      # DynamoDB table for state locking
      set_backend    = optional(bool, false) # Flag to set backend
      }), null
    )

    # Secrets for GitHub Actions
    secrets = optional(list(object({
      name  = string # Secret name
      value = string # Secret value
    })), [])

    # Variables for GitHub Actions
    vars = optional(list(object({
      name  = string # Variable name
      value = string # Variable value
    })), [])
  }))
  description = "List of environments with their configurations"
  validation {
    condition     = length(var.environments) >= 0
    error_message = "Environments list is optional but must be a list of objects."
  }
}

variable "state_config" {
  type = object({
    bucket         = optional(string)
    key            = optional(string)
    region         = optional(string)
    dynamodb_table = optional(string)
    set_backend    = optional(bool, false)
    key_prefix     = optional(string, "terraform-state-files")
  })
  description = "Configuration for Terraform state storage"

  default = {}
}

variable "repo" {
  type = object({
    collaborators = optional(map(string), {})
    create_repo   = optional(bool, true)
    description   = optional(string, "")
    enforce_prs   = optional(bool, true)
    codeowners    = optional(string, "")
    vars = optional(list(object({
      name  = string
      value = string
    })), [])
    secrets = optional(list(object({
      name  = string
      value = string
    })), [])
    admin_teams            = optional(list(string), [])
    create_codeowners      = optional(bool, false)
    pull_request_bypassers = optional(list(string), [])
    github_organization_teams = optional(list(object({
      slug = string
      id   = string
    })), [])
    auto_init          = optional(bool, true)
    is_private         = optional(bool, false)
    is_template        = optional(bool, false)
    template_repo_org  = optional(string, null)
    template_repo      = optional(string, null)
    name               = string
    repo_org           = string
    repo_topics        = optional(list(string), [])
    archive_on_destroy = optional(bool, false)
    extra_files = optional(list(object({
      path    = string,
      content = string
    })), [])
    managed_extra_files = optional(list(object({
      path    = string,
      content = string
    })), [])
    working_dir = optional(string, ".")
    app_dir     = optional(string, "app")

    # App workflow deploy target:
    # - "s3"     React build -> S3/CloudFront (default)
    # - "ecr"    Docker build -> ECR
    # - "worker" static site build -> Cloudflare Workers (static assets)
    deploy_target      = optional(string, "s3")
    ecr_image_name     = optional(string, null) # defaults to repo name if null
    ecr_dockerfile     = optional(string, "Dockerfile")
    ecr_docker_context = optional(string, ".")
    ecr_use_submodules = optional(bool, false)
    ecr_cron_schedule  = optional(string, "") # e.g. "0 0 1 * *"; empty disables the schedule trigger

    # Cloudflare Workers settings (deploy_target = "worker")
    worker_compatibility_date = optional(string, "2026-01-01")

    # AI harness: opencode agents, Agent Skills and the scheduled
    # develop-ticket / feature-brainstorm workflows. Off by default. Enabling it
    # requires the repo-level secrets and variables listed in the bootstrap
    # skill (LiteLLM + Linear), and a runner that can reach the LiteLLM gateway.
    ai_harness        = optional(bool, false)
    ai_harness_runner = optional(any, ["self-hosted", "linux", "x64"])
    ai_harness_model  = optional(string, "litellm/opencode/glm-5.2")

    # Scheduled agent: a cron-triggered workflow that runs a repo-owned Python
    # entrypoint which drives opencode against the LiteLLM gateway, on the
    # self-hosted runner. Independent of `environments` (repository-level
    # vars/secrets only) and of AWS. Leave null to disable.
    scheduled_agent = optional(object({
      runner          = optional(any, ["self-hosted", "linux", "x64"])
      python_version  = optional(string, "3.12")
      cron            = optional(string, "0 7 * * *")
      command         = optional(string, "python agents/run.py")
      gateway_url     = optional(string, "http://litellm.internal:4000/v1")
      model_var       = optional(string, "AI_MODEL")
      env_vars        = optional(list(string), [])
      env_secrets     = optional(list(string), [])
      timeout_minutes = optional(number, 60)
    }), null)
  })
  description = "Configuration for the GitHub repository"

  validation {
    condition     = contains(["s3", "ecr", "worker"], var.repo.deploy_target)
    error_message = "repo.deploy_target must be one of: s3, ecr, worker."
  }
}
