# Remote is read from the Incus client config (~/.config/incus).
# Created with `incus remote add tahi ... --token ...` (trust token, see iac/README.md).
provider "incus" {
  remote {
    name    = "tahi"
    default = true
  }
}
