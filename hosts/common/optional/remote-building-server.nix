{pkgs, ...}: {
  # create user for remote builds (on remote machine)
  users.users."nixremote" = {
    shell = pkgs.bash;
    home = "/home/nixremote";
    createHome = true;
    description = "Remote Nix Builder";
    isSystemUser = true;
    openssh.authorizedKeys.keys = [
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAnSxwfUH0qRqbnEwJhSJG2N2Ho+svd5fRtwsO5gIBWantxxJ7h7QERk/1rkeCGqZolJzbfhbrkaDyxxombQvjm9CTxX/6izGGD8ZdN/NK6mYxOmKz1AbAqaZhbb4DbjyLzgRsTy+Xabd7cKLWsCylWcal3vUfEDpWiC6xhh9BYN59Z5fo4Zo2gNZnWps3ZT8c2wD7J5U+uWtczu/vRDePhPyUzCjiKYFumTdUoBONEaTD9SyTByRvr7UT4U++1PM5l5VmroEB7NHciY/ARkYe75ZLE8GCUDGtCWtZjP3TdgoB6DWB+fv752sQZhsCnVs3fkTiinglowzfbtc8JxRVycPPT5ASL7xqThSSFNwE7/JD/IDo+Zn4vDLJHHX2zg3pQw560iOEE3Boq4igDt3xeEWOClyHwFvOY7Mh5bDfxqNex9zry1lrFPY/ucKdooZcab37N0gCD97djV+VWYoN/LCcHt2RV5irV2qz2oH630jwyMz8yXl/8pt12nC2sMNrEUVtSWJjUGIZj34FzXuCLMxmtMGEIy22W8ij85KhQBLFVCd2//KK4PlKPPbWOl+C7IbZbGbwc2uJrDDJA+Eelnzf6FRxk7UEEvueSB8Bf9VemIqyzbbnJbKSGdJGT+RNik+3bW7egXqmOp4/ZFOeVv/Xg8oXMqYRFV1fvCVG3I63ouYm6FQiFtTOjcXgR3/4jUvoQFD1/b6VI1q72VkaDudGQJVWXnZSOA0zgCV2GshCVekZmdJfcsmFxMfz+dIN5JghTUkretkK8tPVgnG5yjfH+9f97evcnJLrNkMdhFE4i5hPG1HHVEeV0NwrnGrRLKQCqiTmf7ZmKg6iZsL1ZwDMig82qy/unFxyOiE9q1VvDRwlFuggaJFBdgYj7y3+ps3u3M0aPJfHA2tVR62G4Slf6g6M9sF8onfuRTVjhuhgCPnNaSVyIlaxyrsxKxLGupokrjPdpFmNhL9kLijEnFmjHPHL1v1i7a0IwhiT0OkpImqu1QrskTkHtJV/MwomHe/XH4UVe5IFbiLBa+fPo05LSzOZdLxSvUjzxymqMspcDumpfMwzoKC6Z6TJNiIWGC8Jxys2M5kw/wxbmnXedubV8BDbi21qJT4vTUvk7jHiYqIIWWiCrzt/sB2xXz5LC8vTIlzBUrkPhqZLRb6DkAj4mkYRXD3o0VA45owGiS+mT4m86mIzC6NC/ubeI/hGXffFdsFjYRAKZTwwhqgp4PvIgZ/I+o844JteUqRkks9sEaUU+IghZXW6/B+TNIUPdajBMoKFSRdeo0728K8YtsKR6ng90embz4lfRHyIkNFdtvvQ0cbXUT3jLUMrpWqEHokaSkd1VUeXKn0T3BsnejpguTr0BYV4w/UPwA/0WgvNB2fcmaoHVq5LITtoGLB6tIiZGaXcokzeliZOnB8MlZRpSMszXhg4/blTxh+RqNqfSFOP7P/Eg0V+OsXjV5I/e8tvVoKZDok/K8vYq1fwmpJD676NvqilML1OaGLX4Tx3MLA3AYztWPH/Wkbo5yUGl+qf46/btn7rLkInfchBJmi9D3DNbHnB0OvnE+A8bruFaI5M0vxd6cvMHXcieOWzViJH9St7oAK5vGvRsoOGWiO5kb+hteUU/tfkSmFsOY9eDyBBQ9kCCbeINGiD2unCONeqqDBWtIg7lBVQ2+90o252B9sGGRHAYqSNMlE3O5PVPhKqKisZX1xYhFWW0eKoEK9X6Wev8GRTepSYUr7m1AChtuHE0+yLMd97AzCSLyJOsSmdpxkQJgGWiVMv5NQb nixremote@jupiter"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJyQ2UcvWgSj07A5ezunVR2C7be24PprkD4vV+kU1Tou nixremote@jupiter"
    ];
    group = "nixremote";
  };

  users.groups."nixremote" = {};

  nix.settings.trusted-users = ["nixremote"];
}