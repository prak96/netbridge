
# ### Azure LOAD BALANCER Configurations


# # Internal Azure LOAD BALANCER
# resource "azurerm_lb" "LB" {
# #   count = length(var.env_names)       ## Since required multiple VMs to be in the backend Pools of my SINGLE/ONLY Internal Load Balancer

#   location            = azurerm_resource_group.my_rg.location
#   name                = "${local.my_tags.project}-${local.my_tags.usedBy}-LB"
#   resource_group_name = azurerm_resource_group.my_rg.name
#   sku = "Standard"
#   sku_tier = "Regional"

#   frontend_ip_configuration {

#     name = "internal-frontend"
#     subnet_id = azurerm_subnet.subnet[0].id
#     private_ip_address_allocation = "Dynamic"
#   }
#   tags = merge(local.my_tags, {
#     "service" = "internalLoadBalancer"
#   })
# }


# # Azure Load Balancer Backend POOLs
# resource "azurerm_lb_backend_address_pool" "LBpool" {
#     count = length(var.env_names)
#     loadbalancer_id = azurerm_lb.LB.id
#     name = "${local.my_tags.project}-${var.env_names[count.index]}-LBpool"    
# }

# # Azure Load Balancer PROBE
# resource "azurerm_lb_probe" "LBprobe" {
#     count = length(var.env_names)

#     loadbalancer_id = azurerm_lb.LB.id
#     name = "${local.my_tags.project}-${var.env_names[count.index]}-LBprobe"

#     port = 80
#     protocol = "Tcp"

# }

# # Azure Load Balancing RULE
# resource "azurerm_lb_rule" "httpRule" {
#     count = length(var.env_names)

#     frontend_port = 8080 + count.index
#     frontend_ip_configuration_name = "internal-frontend"
#     backend_port = 80
#     loadbalancer_id = azurerm_lb.LB.id
#     name = "${local.my_tags.project}-${var.env_names[count.index]}-LBrule"
#     protocol = "Tcp"
#     probe_id = azurerm_lb_probe.LBprobe[count.index].id
# }

# # VM association with LB Backend Pool
# resource "azurerm_network_interface_backend_address_pool_association" "VMassociate" {
#     count = length(var.env_names)
#     backend_address_pool_id = azurerm_lb_backend_address_pool.LBpool[
#         floor(count.index / 2)
#     ].id
#     ip_configuration_name = "internal"
#     network_interface_id = azurerm_network_interface.vmnic[count.index].id
# }