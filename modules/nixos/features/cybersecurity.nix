# Cyber security.
# Find package and option names at https://search.nixos.org
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.cybersecurity.enable = lib.mkEnableOption "cyber security tools";

  config = lib.mkIf config.features.cybersecurity.enable {
    environment.systemPackages = with pkgs; [
      # Scanning and traffic
      nmap
      tcpdump
      netcat-openbsd
      socat

      # Passwords
      hashcat
      john

      # Exploitation
      metasploit

      # Web testing (point FoxyProxy at Burp to intercept Brave's traffic)
      burpsuite
      ffuf
      sqlmap

      # Recon and OSINT
      subfinder
      exiftool
    ];

    # Wireshark
    programs.wireshark = {
      enable = true;
      package = pkgs.wireshark; # the GUI version
    };
    users.users.${config.mainUser}.extraGroups = [ "wireshark" ];

    # OpenCL on AMD graphics cards (ROCm), so hashcat can use the GPU
    hardware.amdgpu.opencl.enable = config.device.gpu.amd.enable;

    # Browser extensions (installed in Brave, see browser.nix)
    programs.chromium.extensions = [
      "gcknhkkoolaabfmlnjonogaaifnjlfnp" # FoxyProxy
      "jjalcfnidlmpjhdfepjhjbhnhkbgleap" # Shodan
      "glhjgodpcooejchnadnlhifaeokhfncc" # VirusTotal URL Scanner
      "efbjojhplkelaegfbieplglfidafgoka" # VT4Browsers + Google TI
      "gppongmhjkpfnbhagpmjfkannfbllamg" # Wappalyzer
    ];
  };
}
