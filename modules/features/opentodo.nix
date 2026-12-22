{ den, ... }:
{
  den.aspects.romm = {
    includes = [
      den.aspects.reverse-proxy
    ];

    nixos =
      { config, ... }:
      let
        port = 12712;
        data-path = "/var/lib/opentodo";
      in
      {

        sops = {
          secrets = {
            "opentodo/oidc-client-id" = { };
            "opentodo/oidc-client-secret" = { };
          };
          templates."opentodo-secrets.env".content = ''
            OPENTODO_OIDC_CLIENT_ID=${config.sops.placeholder."opentodo/oidc-client-id"}
            OPENTODO_OIDC_CLIENT_SECRET=${config.sops.placeholder."opentodo/oidc-client-secret"}
          '';
        };

        # Ensure directories exist with sane permissions
        systemd.tmpfiles.rules = [
          "d ${data-path} 0750 65532 65532 -"
        ];

        virtualisation.oci-containers.containers.opentodo = {
          # update-image: ^[0-9]+\.[0-9]+\.[0-9]+$
          image = "ghcr.io/opentodoapp/opentodo:1.25.2";
          volumes = [
            "${data-path}:/data"
          ];
          ports = [
            "127.0.0.1:${toString port}:8080"
          ];
          environment = {
            OPENTODO_BASE_URL = "https://opentodo.${config.reverseProxy.baseDomain}";
            OPENTODO_BIND = "127.0.0.1";
            OPENTODO_ALLOW_SIGNUP = "false";
            OPENTODO_SESSION_DAYS = "90";
            OPENTODO_OIDC_ISSUER = "https://pocketid.${config.reverseProxy.baseDomain}";
            OPENTODO_OIDC_DISPLAY_NAME = "PocketID";
            OPENTODO_OIDC_SSO_ONLY = "true";
          };
          environmentFiles = [
            config.sops.templates."opentodo-secrets.env".path
          ];
        };

        reverseProxy.hosts.opentodo.httpPort = port;
      };
  };
}
