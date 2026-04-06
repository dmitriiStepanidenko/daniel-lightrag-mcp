{
  description = "Flake for the Daniel LightRAG MCP server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          python = pkgs.python312;
          package = python.pkgs.buildPythonApplication {
            pname = "daniel-lightrag-mcp";
            version = "0.1.0";
            pyproject = true;
            src = ./.;

            nativeBuildInputs = with python.pkgs; [
              setuptools
              wheel
            ];

            propagatedBuildInputs = with python.pkgs; [
              anyio
              httpx
              mcp
              pydantic
            ];

            doCheck = false;

            meta = with pkgs.lib; {
              description = "MCP server for LightRAG integration";
              homepage = "https://github.com/daniel/daniel-lightrag-mcp";
              license = licenses.mit;
              mainProgram = "daniel-lightrag-mcp";
              platforms = platforms.linux;
            };
          };
        in
        {
          default = package;
        }
      );

      apps = forAllSystems (
        system:
        let
          pkgs = self.packages.${system}.default;
        in
        {
          default = {
            type = "app";
            program = "${pkgs}/bin/daniel-lightrag-mcp";
          };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          python = pkgs.python312;
          pythonEnv = python.withPackages (
            ps: with ps; [
              anyio
              black
              build
              httpx
              isort
              mcp
              mypy
              pip
              pydantic
              pytest
              pytest-asyncio
              pytest-cov
              pytest-mock
              setuptools
              wheel
            ]
          );
        in
        {
          default = pkgs.mkShell {
            packages = [
              pythonEnv
              self.packages.${system}.default
            ];
          };
        }
      );

      nixosModules.default = { lib, pkgs, config, ... }:
        let
          cfg = config.programs."daniel-lightrag-mcp";
        in
        {
          options.programs."daniel-lightrag-mcp" = {
            enable = lib.mkEnableOption "Daniel LightRAG MCP CLI package";

            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.system}.default;
              description = "Package to install for the Daniel LightRAG MCP CLI.";
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];
          };
        };

      homeManagerModules.default = { lib, pkgs, config, ... }:
        let
          cfg = config.programs."daniel-lightrag-mcp";
        in
        {
          options.programs."daniel-lightrag-mcp" = {
            enable = lib.mkEnableOption "Daniel LightRAG MCP CLI package";

            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.system}.default;
              description = "Package to install for the Daniel LightRAG MCP CLI.";
            };
          };

          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];
          };
        };
    };
}
