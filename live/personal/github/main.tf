locals {
  repo = {
    name        = "personal"
    description = "Personal agent: finances + emails (budget tracking, alerts, reports)"
    # The repository already exists (Gloweet/personal); manage it in place.
    # `description`/`is_private` are not applied when create_repo = false (only
    # vars, secrets and files are); `is_private` gates branch protection.
    create_repo = false
    repo_org    = "Gloweet"
    is_private  = true

    # No environment, no AWS, no app deploy target: this repository only hosts
    # scheduled agents. `standalone = false` below keeps Terraform/deploy
    # scaffolding out; `scheduled_agent` is independent of both.
    scheduled_agent = {
      runner         = ["self-hosted", "linux", "x64"]
      python_version = "3.12"
      cron           = "0 7 * * *" # daily, 07:00 UTC
      command        = "python3 agents/run.py"
      gateway_url    = "http://litellm.internal:4000/v1"
      model_var      = "AI_MODEL"
      env_vars       = ["AI_MODEL", "ACTUAL_SYNC_ID", "ACTUAL_MCP_URL", "GOOGLE_EMAIL"]
      env_secrets = compact([
        "LITELLM_MASTER_KEY",
        "DISCORD_BUDGET_WEBHOOK",
        "ACTUAL_PASSWORD",
        var.actual_mcp_token != "" ? "ACTUAL_MCP_TOKEN" : "",
        # Gmail app password for the himalaya CLI (IMAP).
        "GOOGLE_APP_PASSWORD",
        # GitHub reserves the `GITHUB_` secret prefix, so the personal PAT
        # cannot be stored as GITHUB_PERSONAL_PAT.
        "PERSONAL_GITHUB_PAT",
      ])
      timeout_minutes = 60
    }

    # Repository-level (not environment) configuration.
    vars = [
      {
        name  = "AI_MODEL"
        value = var.ai_model
      },
      {
        name  = "ACTUAL_SYNC_ID"
        value = var.actual_sync_id
      },
      {
        name  = "ACTUAL_MCP_URL"
        value = var.actual_mcp_url
      },
      {
        name  = "GOOGLE_EMAIL"
        value = var.google_email
      },
    ]

    secrets = concat(
      [
        {
          name  = "LITELLM_MASTER_KEY"
          value = var.litellm_master_key
        },
        {
          name  = "DISCORD_BUDGET_WEBHOOK"
          value = var.discord_budget_webhook
        },
        {
          name  = "ACTUAL_PASSWORD"
          value = var.actual_password
        },
        {
          name  = "GOOGLE_APP_PASSWORD"
          value = var.google_app_password
        },
        {
          # `GITHUB_` is a reserved secret prefix on GitHub.
          name  = "PERSONAL_GITHUB_PAT"
          value = var.github_personal_pat
        },
      ],
      nonsensitive(var.actual_mcp_token) != "" ? [
        {
          name  = "ACTUAL_MCP_TOKEN"
          value = var.actual_mcp_token
        }
      ] : []
    )

    # The agent's Python entrypoint, dependencies and daily prompt live in this
    # root and are committed into the target repository.
    managed_extra_files = [
      {
        path    = "agents/run.py"
        content = file("${path.module}/files/run.py")
      },
      {
        path    = "requirements.txt"
        content = file("${path.module}/files/requirements.txt")
      },
      {
        path    = "prompts/daily.md"
        content = file("${path.module}/files/daily.md")
      },
      {
        path    = ".opencode/opencode.jsonc"
        content = file("${path.module}/files/opencode.jsonc")
      },
    ]
  }
}

module "github_actions" {
  source              = "../../.."
  standalone          = false
  repo                = local.repo
  github_organization = var.github_organization
  github_token        = var.github_token
  environments        = []
}
