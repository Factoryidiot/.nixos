{

  boot.kernelParams = [
    "zswap.enabled=0" # disabled in favor of dedicated high-priority zramSwap
  ];

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    priority = 100;
    memoryPercent = 50;
  };

}
