locals {
  scheduled_agent_enabled = var.repo.scheduled_agent != null

  # `runner` accepts a single label ("ubuntu-latest") or a list of labels.
  # Guarded so the local still resolves when `scheduled_agent` is null.
  scheduled_agent_runs_on = try(
    can(tolist(var.repo.scheduled_agent.runner))
    ? tolist(var.repo.scheduled_agent.runner)
    : [tostring(var.repo.scheduled_agent.runner)],
    ["self-hosted"]
  )

  scheduled_agent_workflow = local.scheduled_agent_enabled ? templatefile(
    "${path.module}/workflow-templates/standalone/scheduled-agent.tftpl",
    {
      cron            = var.repo.scheduled_agent.cron
      runs_on         = jsonencode(local.scheduled_agent_runs_on)
      python_version  = var.repo.scheduled_agent.python_version
      command         = var.repo.scheduled_agent.command
      gateway_url     = var.repo.scheduled_agent.gateway_url
      model_var       = var.repo.scheduled_agent.model_var
      env_vars        = var.repo.scheduled_agent.env_vars
      env_secrets     = var.repo.scheduled_agent.env_secrets
      timeout_minutes = var.repo.scheduled_agent.timeout_minutes
    }
  ) : ""
}

# Scheduled agent workflow: daily cron (plus manual dispatch) that runs the
# repo-owned Python entrypoint, which drives opencode through LiteLLM. Written
# without a GitHub environment: all credentials are repo-level vars/secrets.
resource "github_repository_file" "scheduled_agent_workflow" {
  count               = local.scheduled_agent_enabled ? 1 : 0
  repository          = local.repo.name
  file                = ".github/workflows/scheduled-agent.yml"
  overwrite_on_create = true
  content             = local.scheduled_agent_workflow
  branch              = local.repo.default_branch
  lifecycle {
    ignore_changes = [
      branch,
    ]
  }
}

# Pinned opencode CLI + LiteLLM provider config, copied verbatim from the AI
# harness (PR #1) so there is a single implementation. Kept in sync by Terraform
# because the workflow depends on its exact input names.
resource "github_repository_file" "scheduled_agent_setup_opencode" {
  # The AI harness already writes this same path when enabled; never manage it twice.
  count               = local.scheduled_agent_enabled && !local.ai_harness_enabled ? 1 : 0
  repository          = local.repo.name
  file                = ".github/actions/setup-opencode/action.yml"
  overwrite_on_create = true
  content             = file("${path.module}/workflow-templates/ai-harness/actions/setup-opencode/action.yml")
  branch              = local.repo.default_branch
  lifecycle {
    ignore_changes = [
      branch,
    ]
  }
}
