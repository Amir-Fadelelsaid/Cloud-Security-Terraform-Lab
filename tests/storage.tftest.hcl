mock_provider "azurerm" {}
mock_provider "random" {}

run "storage_baseline" {
  command = plan
  assert {
    condition = (
      azurerm_storage_account.security_storage.min_tls_version == "TLS1_2" &&
      azurerm_storage_account.security_storage.https_traffic_only_enabled &&
      !azurerm_storage_account.security_storage.allow_nested_items_to_be_public &&
      azurerm_storage_account.security_storage.blob_properties[0].delete_retention_policy[0].days == 14 &&
      length(azurerm_monitor_diagnostic_setting.blob_activity) == 0
    )
    error_message = "Unexpected storage baseline or opt-in logging enabled."
  }
}

run "logging_enabled" {
  command = plan
  variables {
    enable_blob_logs = true
    recovery_days    = 30
  }
  assert {
    condition = (
      toset([for log in azurerm_monitor_diagnostic_setting.blob_activity[0].enabled_log : log.category]) == toset(["StorageRead", "StorageWrite", "StorageDelete"]) &&
      azurerm_storage_account.security_storage.blob_properties[0].delete_retention_policy[0].days == 30
    )
    error_message = "Expected three blob log categories and a 30-day recovery window."
  }
}

run "reject_fraction" {
  command = plan
  variables {
    recovery_days = 1.5
  }
  expect_failures = [var.recovery_days]
}
