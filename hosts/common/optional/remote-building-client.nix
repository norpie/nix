{lib, ...}: let
  buildHosts = ["jupiter.local" "jupiter.vpn"];
in {
  nix = {
    settings = {
      trusted-users = ["nixremote"];
    };
    buildMachines = map (hostName: {
      inherit hostName;
      system = "x86_64-linux";
      protocol = "ssh-ng";
      sshUser = "nixremote";
      sshKey = "/root/.ssh/nixremote";
      maxJobs = 1;
      speedFactor = 1;
      supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
    }) buildHosts;
    distributedBuilds = true;
  };

  # ssh prefers jupiter's ML-DSA key and rejects the host when root's known_hosts
  # only has its older keys, so accept-new isn't enough.
  programs.ssh.knownHosts.jupiter = {
    hostNames = buildHosts;
    publicKey = "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAY9mEanvB3sOTc18W6rdyDxjBokM7Igz1haV3EINjyfPU8eI4A59gMH3rXHF0Tdqm06aZEuhLrdSrkTwLLl3ZORfInmtT/yTGquejF6VrStS3lRHDkRk2RmUa2Cy6/r+3vncj7NF9r2kE+gq9t7xBuHv4ju8uKzRk2N0lGzvtNCUU9IrWFvvX4UXOD3W6dcNOt5B6PWoc5JsISpoj4V6W9hWJETRkrfaKDKxwgokcF0Zssa2055S8hEr2xeJpApt8i6hPOh3DVFZxV5o3BbqqX+Bjbk1xylT6XosUVWg7jMDdgCGJSs0Bt6el0h785M20oVEWmCGLnJSSMosJGQGt0omWya7yeD4+d6uENuz/8I6ZFGW1c0JlGnaJnK4iIbsrK46Afcj/UAyDRXnLnIN3MCT8j3z6nC1TWHOwGlp75+e8HLnCAVIQl+DY4d3t7tL/GxiRfSGkWniOPbrejCMYit48rmuc5zG685kWBojpXDBjIngLDDw6XWtd9a0fHX/EPbOYNTDGt1atsOLpZ2E/ljZ52Spd0ZnVFHSHbdrD4CNjE9xDcx19g76dazuDN/s3DNDOTq5e72e8hlGdMhAYh4SwUC/e7U5aam0PVQ8NPmr4xQs2IBDwvCVf0GE8BQMMob0GsP79/g2dDBMnvV1GXdGReE4PXkHvLTa6BXf+XF0ZTXWCY6OUJ30m244VHUfMlT6ObGPeLQALk8JPuX5dB9eoZwwJwUt4/o5mtKmR2HW2bPJR6/avw1Yi9+g4QKKGU0Z0dqzwmbQRl21U75pYfxXnj4sT2XgZRSo5BkxlsdUevwwRlY/ts2Gno1laG83KplwUfE/nGGbYYzd4ackgNvIpEL3goJ0PoFQmgwZ9Pr1kcDU2lUTktahnSDVcGXRX0mo0FChyunXz7JweInmMMkV7/j+83S4JLPVHXr9LCIifQ2qeZ1ukwn9AbHzkTyF9mTqyni5osp+qMpf/btoA3B0zjolvhrWlFu/WSb+Rczdeq4kA49ZbITDubQXLES6UUIeOwihktILHUFLOhwIDIgttDahX5gTt4uuLTFfHVOVCK0jyF2lLvXNywBywtKmWGKxrjQ9b5hJ89BEVw1hfEs5829iiLXdIE/9pwXB0uSA74vwuduEpLlGShEsX8wruylevqrGaZnHg0i9ouNBohw/tFwJDtTjX+5KXbX9O5oGd41a2E916Hby1iOCU1KQetU+m3cxpa8IG1efCcA6EEWch6gh90xo/qmGZ1RgYTwO/xDxdRKA81nTfEiNvanEB8sv1EHH4iMXPBFSVbc3MUIQgGyjByn9v6xeVAzMQXPtR4KQ6FdWOTtiV76+VZqEfdPzSx3gU6syIH9vjLc1n2zyjgsm6nNRis2LEjbfKk26W+WA2wfbIXzuje3jtMtbibw8Bys7wOWDn78qeM6OE6LMjzJq6ym+9asuleZqaS26A/Pv3F0io01hs1agJ+UwE5WHAEHMYMlueNAWI5aTMbKTZeoFO4lTlY4WqZ2ZGRq2V7QXyVGc4/SXWDaDbqe03mLd5xZd5Sqi+YFwgV3uASyupV6IGKS9HfFErZxPeutstJbMXGnDJpmjCzxwKp21Pqq1F69WXvKmNa+EHmA1bLt8ddtFw2JDtd4PHW7OFqwtIdyH/P/tCqfM+YweuayeJ3yLBkPwAQoMVo9Ahlj7Y0JFVPAfzGpL0YdvX1S3DGpKX55WNWJ4p9eLVXNbggReqKrX691g1D/YQX+Yp686QzAWMlX5x4k/NxE92ewdFJFToyv7HKI+IE62zo+P3o5Kg";
  };

  # Configure SSH for root to connect to build machines
  programs.ssh.extraConfig = ''
    Match host jupiter.local,jupiter.vpn localuser root
        User nixremote
        IdentityFile /root/.ssh/nixremote
        StrictHostKeyChecking accept-new
        IdentitiesOnly yes
  '';
}
