variable "recovery_days" {
  description = "Soft delete window for blobs in the lab storage account."
  type        = number
  default     = 14
  validation {
    condition     = var.recovery_days >= 1 && var.recovery_days <= 365 && floor(var.recovery_days) == var.recovery_days
    error_message = "Specify a whole number of days between 1 and 365."
  }
}

variable "enable_blob_logs" {
  description = "Send blob access logs to Log Analytics. Ingestion can incur charges."
  type        = bool
  default     = false
}

resource "azurerm_monitor_diagnostic_setting" "blob_activity" {
  count                          = var.enable_blob_logs ? 1 : 0
  name                           = "blob-activity"
  target_resource_id             = "${azurerm_storage_account.security_storage.id}/blobServices/default"
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.soc_logs.id
  log_analytics_destination_type = "Dedicated"

  dynamic "enabled_log" {
    for_each = toset(["StorageRead", "StorageWrite", "StorageDelete"])
    content {
      category = enabled_log.value
    }
  }
}
