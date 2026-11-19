$template = "D:\VS CoDe\Project\netBridge\netBridge\netbridge.json"
$templatepara = "D:\VS CoDe\Project\netBridge\netBridge\netbridge.parameter.json"
$rg = 'netbridge-rg'
$loc= 'eastasia'

New-AzResourceGroup -Name $rg -Location $loc

New-AzResourceGroupDeployment `
-Name netbridgeDeploy `
-ResourceGroupName $rg `
-TemplateFile $template `
-TemplateParameterFile $templatepara -verbose



# $siloName = 'store015233'
# $siloType = 'Standard_LRS'
# $loc = "east us"
# $rgName = "revisit-RG"
# New-AzStorageAccount -name $siloname -resourcegroupname $rgName -type $siloType -location $loc