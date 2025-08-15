{
	description = "A flake to run Plex Media Server";

	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
	};

	outputs = { self, nixpkgs }:
		let
			plex-overlay = final: prev: {
				plexRaw = prev.plexRaw.overrideAttrs (oldAttrs: rec {
					version = "1.42.1.10060-4e8b05daf";

					src = 
						if final.stdenv.hostPlatform.system == "aarch64-linux" then
							final.fetchurl {
								url = "https://downloads.plex.tv/plex-media-server-new/${version}/debian/plexmediaserver_${version}_arm64.deb";
								sha256 = "sha256-8QxjWxeortw/Oj1dbK2N/55/tTQ4TWAeuDKj496RsOc=";

							}
						else
							final.fetchurl {
								url = "https://downloads.plex.tv/plex-media-server-new/${version}/debian/plexmediaserver_${version}_amd64.deb";
								sha256 = "sha256-8QxjWxeortw/Oj1dbK2N/55/tTQ4TWAeuDKj496RsOc=";
							};

				});
			};

			forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
		in
			{
			packages = forAllSystems (system:
				let
					pkgs = import nixpkgs {
						inherit system;
						overlays = [ plex-overlay ];
						config.allowUnfree = true;

					};
				in
				{
					default = pkgs.plex;
				}
			);

			apps = forAllSystems (system:
				let
					pkgs = import nixpkgs {
						inherit system;
						overlays = [ plex-overlay ];
						config.allowUnfree = true;
					};
				in
				{
					default = {
						type = "app";
						program = pkgs.lib.getExe pkgs.plex;
					};
				}
			);
		};
}
