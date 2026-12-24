terraform {
  required_version = ">= 1.6"
  backend "local" {}
  required_providers {
    pocketid = {
      source  = "pocket-id/pocketid"
      version = "~> 3.1.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

variable "domain" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9-]+(\\.[a-z0-9-]+)+$", var.domain))
    error_message = "Provide a DNS domain, without a scheme or path."
  }
}

provider "pocketid" {
  base_url = "https://login.${var.domain}"
}

locals {
  apps = {
    for file in fileset("${path.module}/../apps", "*/oidc.yaml") :
    dirname(file) => yamldecode(file("${path.module}/../apps/${file}"))
  }
  sites = { for id in keys(local.apps) : id => "https://${id}.${var.domain}" }
}

data "pocketid_group" "access" {
  for_each = toset([for app in local.apps : app.group])
  name     = each.key
}

resource "pocketid_client" "app" {
  for_each = local.apps
  name     = each.value.name
  callback_urls = [for path in each.value.callbacks :
    startswith(path, "/") ? "${local.sites[each.key]}${path}" : path
  ]
  logout_callback_urls = try([for path in each.value.logout_callbacks : "${local.sites[each.key]}${path}"], null)
  is_public            = each.value.public
  pkce_enabled         = true
  token_signing_alg    = "RS256"
  allowed_user_groups  = [data.pocketid_group.access[each.value.group].id]

  lifecycle {
    prevent_destroy = true
    precondition {
      condition     = contains(["home-users", "server-admins"], each.value.group) && alltrue([for path in each.value.callbacks : (startswith(path, "/") && !strcontains(path, "*")) || path == "app.immich:///oauth-callback"])
      error_message = "Require an approved access group and explicit redirect paths."
    }
  }
}

resource "random_password" "app" {
  for_each = merge([for id, app in local.apps : {
    for key in try(app.passwords, []) : "${id}/${key}" => key
  }]...)
  length  = each.value == "APP_KEY" ? 48 : 32
  special = false
}

locals {
  settings = { for id, app in local.apps : id => merge(
    {
      SITE_URL       = local.sites[id]
      IDP_URL        = "https://login.${var.domain}"
      OIDC_CLIENT_ID = pocketid_client.app[id].id
    },
    app.public ? {} : { OIDC_CLIENT_SECRET = pocketid_client.app[id].client_secret },
    { for key in try(app.passwords, []) : key => random_password.app["${id}/${key}"].result }
  ) }
}

# Only the deployment script consumes this. Never print it in CI or on a terminal.
output "deployment" {
  sensitive = true
  value = { for id, settings in local.settings : id => {
    env  = settings
    port = jsondecode(file("${path.module}/../apps/${id}/config.json")).port
    files = { for file in fileset("${path.module}/../apps/${id}", "*.tftpl") :
      trimsuffix(file, ".tftpl") => templatefile("${path.module}/../apps/${id}/${file}", settings)
    }
  } }
}
