variable "github_organization" {
  type        = string
  description = "The GitHub organization name"
  sensitive   = false
}

variable "github_token" {
  type        = string
  description = "GitHub PAT with repo-admin scope (manage repo vars, secrets, files) plus read:org (the module reads org teams)"
  sensitive   = true
}

variable "ai_model" {
  type        = string
  description = "Model id passed to opencode, e.g. litellm/opencode/glm-5.2"
  default     = "litellm/opencode/glm-5.2"
}

variable "litellm_master_key" {
  type        = string
  description = "LiteLLM gateway key used by opencode"
  sensitive   = true
}

variable "discord_budget_webhook" {
  type        = string
  description = "Discord webhook for budget alerts"
  sensitive   = true
}

variable "actual_mcp_token" {
  type        = string
  description = "Actual Budget MCP server token"
  sensitive   = true
}

variable "github_personal_pat" {
  type        = string
  description = "Personal GitHub PAT the agent uses for its own actions"
  sensitive   = true
}
