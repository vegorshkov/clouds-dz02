output "vpc_info" {
  description = "VPC Information"
  value = {
    network_id          = yandex_vpc_network.vpc_nat.id
    network_name        = yandex_vpc_network.vpc_nat.name
    public_subnet_cidr  = yandex_vpc_subnet.public.v4_cidr_blocks[0]
    private_subnet_cidr = yandex_vpc_subnet.private.v4_cidr_blocks[0]
    route_table_id      = yandex_vpc_route_table.nat_route.id
  }
}

output "nat_instance_info" {
  description = "NAT Instance Information"
  value = {
    name        = yandex_compute_instance.nat_instance.name
    internal_ip = yandex_compute_instance.nat_instance.network_interface[0].ip_address
    external_ip = yandex_compute_instance.nat_instance.network_interface[0].nat_ip_address
    fqdn        = yandex_compute_instance.nat_instance.fqdn
  }
}

output "bastion_info" {
  description = "Public VM VM Information"
  value = {
    name        = yandex_compute_instance.public_vm.name
    internal_ip = yandex_compute_instance.public_vm.network_interface[0].ip_address
    external_ip = yandex_compute_instance.public_vm.network_interface[0].nat_ip_address
    fqdn        = yandex_compute_instance.public_vm.fqdn
  }
}

output "private_vm_info" {
  description = "Private VM Information"
  value = {
    name        = yandex_compute_instance.private_vm.name
    internal_ip = yandex_compute_instance.private_vm.network_interface[0].ip_address
    fqdn        = yandex_compute_instance.private_vm.fqdn
  }
}

output "connection_instructions" {
  description = "Instructions for testing"
  value       = <<-EOT
    === CONNECTION AND TESTING INSTRUCTIONS ===

    Keys:
    - Public VM: /home/vgorshkov/.ssh/netology-ext-key
    - Private VM: /home/vgorshkov/.ssh/external-shared-key.priv

    1. Connect to bastion:
       ssh -i /home/vgorshkov/.ssh/netology-ext-key ubuntu@${yandex_compute_instance.public_vm.network_interface[0].nat_ip_address}

    2. On bastion check internet:
       ping -c 4 8.8.8.8
       curl ifconfig.me

    3. Copy key to bastion:
       scp -i /home/vgorshkov/.ssh/netology-ext-key /home/vgorshkov/.ssh/external-shared-key.priv ubuntu@${yandex_compute_instance.public_vm.network_interface[0].nat_ip_address}:~/.ssh/

    4. From bastion connect to private-vm:
       ssh -i ~/.ssh/external-shared-key.priv ubuntu@${yandex_compute_instance.private_vm.network_interface[0].ip_address}

    5. On private-vm check internet via NAT:
       ping -c 4 8.8.8.8
       curl ifconfig.me
       traceroute -n 8.8.8.8

    6. Verify external IP matches NAT instance:
       curl ifconfig.me
       Expected IP: ${yandex_compute_instance.nat_instance.network_interface[0].nat_ip_address}

    7. Check route:
       traceroute -n 8.8.8.8
       (should go through 172.16.3.254)
    EOT
}
