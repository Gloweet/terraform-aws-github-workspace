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
  description = "Model id passed to opencode, as <provider>/<model> for the LiteLLM provider, e.g. litellm/opencode/deepseek-v4.1-flash"
  default     = "litellm/opencode/deepseek-v4.1-flash"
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

variable "actual_password" {
  type        = string
  description = "Actual Budget password"
  sensitive   = true
}

variable "actual_sync_id" {
  type        = string
  description = "Actual Budget sync id (file id)"
  sensitive   = false
}

variable "actual_mcp_url" {
  type        = string
  description = "Actual Budget MCP endpoint reachable from the self-hosted runner, e.g. http://actual-mcp.actual.svc.cluster.local:3600/http"
  default     = "http://actual-mcp.actual.svc.cluster.local:3600/http"
}

variable "actual_mcp_token" {
  type        = string
  description = "Bearer token for the Actual Budget MCP endpoint"
  sensitive   = true
  default     = ""
}

variable "google_email" {
  type        = string
  description = "Gmail address the agent reads through himalaya"
}

variable "google_app_password" {
  type        = string
  description = "Google app password for Gmail IMAP (himalaya)"
  sensitive   = true
}

variable "github_personal_pat" {
  type        = string
  description = "Personal GitHub PAT the agent uses for its own actions"
  sensitive   = true
}
