output "db_instance" {
  value = module.db.instance_name
}

output "db_connection_name" {
  value = module.db.connection_name
}

output "db_private_ip" {
  value     = module.db.private_ip_address
  sensitive = true
}

output "db_name" {
  value = module.db.database_name
}
