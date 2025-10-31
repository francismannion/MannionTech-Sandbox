# ---------------------------
# Pure PowerShell (Az) script
# ---------------------------

# Inputs
$SUB = "b5c4c9c4-9810-444e-b46d-fbbace1863d9"
$LOC = "uksouth"
$RG  = "rg-tfstate-lab"
$SA  = ("tfstatelab{0}" -f (Get-Random -Maximum 99999)).ToLower()  # must be globally unique & lowercase
$CN  = "tfstate"
$KEY = "infra/rg/terraform.tfstate"  # blob path/name for your TF state

# 1) Sign in & set subscription
Connect-AzAccount | Out-Null
Set-AzContext -Subscription $SUB

# 2) Resource Group
New-AzResourceGroup -Name $RG -Location $LOC -ErrorAction Stop | Out-Null

# 3) Storage Account (no public blob access, TLS1.2)
$saObj = New-AzStorageAccount `
  -Name $SA `
  -ResourceGroupName $RG `
  -Location $LOC `
  -SkuName Standard_LRS `
  -Kind StorageV2 `
  -MinimumTlsVersion TLS1_2 `
  -AllowBlobPublicAccess:$false `
  -ErrorAction Stop

# 4) (Recommended) grant your current user Blob Data Contributor on this Storage Account (for AAD/RBAC data access)
#    Skip if you already have this role.
$me = Get-AzADUser -UserPrincipalName (Get-AzContext).Account
New-AzRoleAssignment -ObjectId $me.Id -RoleDefinitionName "Storage Blob Data Contributor" -Scope $saObj.Id -ErrorAction SilentlyContinue | Out-Null

# 5) Create a private container using AAD (no keys)
$ctx = New-AzStorageContext -StorageAccountName $saObj.StorageAccountName -UseConnectedAccount
New-AzStorageContainer -Name $CN -Context $ctx -PublicAccess Off -ErrorAction Stop | Out-Null

# 6) Enable blob versioning + soft delete (7 days)
Update-AzStorageBlobServiceProperty -Context $ctx -EnableVersioning $true | Out-Null
Set-AzStorageBlobDeleteRetentionPolicy -Context $ctx -Enable $true -RetentionDays 7 | Out-Null

#
