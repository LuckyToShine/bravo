{
  description = "bravo — a character-first storytelling skill for Claude and AI agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      mkBravo =
        pkgs:
        pkgs.stdenvNoCC.mkDerivation {
          pname = "bravo";
          version = "1.0.0";
          src = self;

          dontBuild = true;
          dontConfigure = true;

          installPhase = ''
            runHook preInstall
            mkdir -p $out
            cp SKILL.md LICENSE README.md logo.webp $out/
            cp -r references $out/
            runHook postInstall
          '';

          meta = with pkgs.lib; {
            description = "Character-first storytelling skill for Claude and AI agents";
            homepage = "https://github.com/LuckyToShine/bravo";
            license = licenses.mit;
            platforms = platforms.all;
          };
        };
    in
    {
      packages = forAllSystems (pkgs: rec {
        bravo = mkBravo pkgs;
        default = bravo;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = pkgs.lib.getExe (
            pkgs.writeShellApplication {
              name = "bravo-install";
              runtimeInputs = [ pkgs.coreutils ]; # macOS cp has no --no-preserve
              text = ''
                target="''${1:-$HOME/.claude/skills/bravo}"
                mkdir -p "$target"
                cp -rL --no-preserve=mode "${self.packages.${pkgs.stdenv.hostPlatform.system}.bravo}/." "$target/"
                echo "Installed bravo skill to $target"
              '';
            }
          );
          meta = {
            description = "Install the bravo storytelling skill into ~/.claude/skills/bravo";
          };
        };
      });

      overlays.default = final: _prev: {
        bravo = mkBravo final;
      };

      homeManagerModules = rec {
        bravo =
          {
            config,
            lib,
            pkgs,
            ...
          }:
          let
            cfg = config.programs.bravo;
          in
          {
            options.programs.bravo = {
              enable = lib.mkEnableOption "bravo storytelling skill";

              package = lib.mkOption {
                type = lib.types.package;
                default = self.packages.${pkgs.stdenv.hostPlatform.system}.bravo;
                description = "The bravo skill package to install.";
              };

              targetDirs = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ".claude/skills/bravo" ];
                description = "Paths relative to $HOME where the skill will be linked.";
              };
            };

            config = lib.mkIf cfg.enable {
              home.file = lib.genAttrs cfg.targetDirs (_: {
                source = cfg.package;
              });
            };
          };
        default = bravo;
      };
    };
}
