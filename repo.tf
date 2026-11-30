# `module.repo` used to be created with `count = 1`. It is now always a single
# module instance (it handles both created and existing repos internally), so
# migrate the existing indexed address to avoid a destroy/recreate of every
# already-applied consumer's repository.
moved {
  from = module.repo[0]
  to   = module.repo
}

module "repo" {
  source                  = "./modules/repo-github"
  create_repo             = var.repo.create_repo
  github_repo_description = var.repo.description
  github_auto_init        = var.repo.auto_init
  repo_org                = var.repo.repo_org
  name                    = var.repo.name
  github_repo_topics      = var.repo.repo_topics
  is_template             = var.repo.is_template
  force_name              = true
  create_codeowners       = var.repo.create_codeowners
  github_codeowners_team  = var.repo.codeowners
  enforce_prs             = var.repo.enforce_prs
  collaborators           = var.repo.collaborators
  github_is_private       = var.repo.is_private
  github_org_teams        = var.repo.github_organization_teams
  archive_on_destroy      = var.repo.archive_on_destroy
  extra_files             = var.repo.extra_files
  managed_extra_files     = var.repo.managed_extra_files
  secrets                 = var.repo.secrets
  vars                    = var.repo.vars
  admin_teams             = var.repo.admin_teams
  pull_request_bypassers  = var.repo.pull_request_bypassers
}

locals {
  # `modules/repo-github` handles both paths: it creates the repo when
  # `create_repo` is true and reads it via a data source otherwise, so the same
  # repo-level vars/secrets/files management works for existing repositories.
  repo = module.repo.github_repo
}
