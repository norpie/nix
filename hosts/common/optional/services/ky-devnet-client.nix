{...}: {
  # Trusts jupiter's *.ky.test sites (ky-devnet.nix). Names resolve through the tailnet's ky.test split-DNS route.
  security.pki.certificateFiles = [./ky-devnet-ca.crt];
}
