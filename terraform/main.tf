terraform {

  required_providers {

    kubernetes = {

      source  = "hashicorp/kubernetes"

      version = "~> 2.32"

    }

  }

}



provider "kubernetes" {

  config_path = "~/.kube/config"

}



# Variables

variable "project" { default = "demo-tf" }

variable "app"     { default = "appache-httpd" }

variable "image"   { default = "registry.access.redhat.com/ubi8/httpd-24" }



# Namespace

resource "kubernetes_namespace_v1" "ns" {

  metadata {

    name = var.project

  }

}



# Deployment

resource "kubernetes_deployment_v1" "deploy" {

  metadata {

    name      = var.app

    namespace = var.project

    labels    = { app = var.app }

  }

  spec {

    replicas = 2

    selector {

      match_labels = { app = var.app }

    }

    template {

      metadata {

        labels = { app = var.app }

      }

      spec {

        container {

          name  = var.app

          image = var.image

          port {

            container_port = 8080

          }

        }

      }

    }

  }

}



# Service

resource "kubernetes_service_v1" "svc" {

  metadata {

    name      = var.app

    namespace = var.project

  }

  spec {

    selector = { app = var.app }

    port {

      name       = "http"

      port       = 8080

      target_port = 8080

    }

    type = "ClusterIP"

  }

}



# Route OpenShift (via kubernetes_manifest)

resource "kubernetes_manifest" "route" {

  manifest = {

    "apiVersion" = "route.openshift.io/v1"

    "kind"       = "Route"

    "metadata" = {

      "name"      = var.app

      "namespace" = var.project

    }

    "spec" = {

      "to" = {

        "kind" = "Service"

        "name" = var.app

      }

      "port" = {

        "targetPort" = "http"

      }

    }

  }

}


