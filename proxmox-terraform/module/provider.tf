# providers.tf
data "sops_file" "secrets" {
  source_file = abspath("${path.module}/../../secrets.sops.yaml")
}
provider "proxmox" {
  # Server Connection: Use 'endpoint' instead of 'pm_api_url' or 'pm_url'
  # API Token: Combine the three values into a single string
  # FORMAT: [User@Realm]![TokenID]=[TokenSecret]
  endpoint  = data.sops_file.secrets.data["tf_proxmox_endpoint"]
  api_token = data.sops_file.secrets.data["tf_proxmox_api_token"]
  insecure  = true
}
