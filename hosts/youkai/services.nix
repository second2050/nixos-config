{ config, lib, ... }:
let
  dns = {
    knot-rs = "knot.${config.networking.fqdn}";
    tranquil-pds = "at.karui.moe";
  };
  dataDirs = "/var/www";
  secretDir = "/var/www/_secrets";
in
{
  services = {
    caddy.virtualHosts = {
      "${dns.tranquil-pds}" = {
        extraConfig = with config.services.tranquil-pds; ''
          encode gzip zstd
          reverse_proxy ${settings.server.host}:${toString settings.server.port}
        '';
      };
      "${dns.knot-rs}" = {
        extraConfig = with config.services.tangled.knot-rs; ''
          encode gzip zstd
          reverse_proxy ${settings.server.listen_addr}
        '';
      };
    };
    atticd = {
      enable = true;
      mode = "monolithic";
      environmentFile = "/etc/atticd.env";
      settings = {
        listen = "127.0.0.101:8080";
        allowed-hosts = [
          "attic.karui.moe"
          "attic.second2050.me"
          "youkai.second2050.me"
        ];
        api-endpoint = "https://attic.karui.moe/";
        chunking = {
          nar-size-threshold = 64 * 1024;
          min-size = 16 * 1024;
          avg-size = 16 * 1024;
          max-size = 256 * 1024;
        };
        compression.type = "zstd";
        garbage-collection.interval = "12 hours";
      };
    };
    tangled = {
      knot-rs = {
        enable = true;
        environmentFile = "${secretDir}/knot-rs.env";
        settings = {
          atproto.plc_directory = "https://plc.directory";
          contact.email = "tangled" + builtins.fromJSON ''"\u0040"'' + "second2050.me";
          homepage.path = "${dataDirs}/knot-rs/homepage";
          lfs.store_path = "${dataDirs}/knot-rs/lfs";
          repo.scan_path = "${dataDirs}/knot-rs/repos";
          secrets.sealed_key_file = "${dataDirs}/knot-rs/sealed_keys";
          server = {
            hostname = dns.knot-rs;
            admins = [
              "did:plc:4sdiudxdt643fc675ntmadii"
              "did:plc:j2oogedeg2eacivzu2247tgp"
            ];
            ssh_listen_addr = "[::]:22";
          };
          ssh.host_key = "${dataDirs}/knot-rs/ssh_host_key";
          xrpc = {
            trusted_proxy_header = "X-Forwarded-For";
            trusted_proxies = [
              "127.0.0.1"
              "::1"
            ];
          };
        };
      };
      spindle = { };
    };
    tranquil-pds = {
      enable = true;
      environmentFiles = [ "${secretDir}/tranquil-pds.env" ];
      dataDir = "${dataDirs}/tranquil-pds";
      database.createLocally = true;
      settings = {
        frontend.enabled = true;
        server.hostname = dns.tranquil-pds;
      };
    };
  };
}
