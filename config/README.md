# School Instance Configuration

This directory contains the configuration files for a specific school instance.

## Files

- **instance.example.json**: A template configuration file.
- **branding/tokens.json**: Design tokens mapping to the instance configuration.

## Setup for a New School

1. **Duplicate Template**: Copy `instance.example.json` to `instance.json`.
   ```bash
   cp instance.example.json instance.json
   ```
2. **Configure**: Edit `instance.json` with the specific school's details (ID, name, domain, branding, modules).
3. **Runtime Loading**: The application reads `instance.json` at startup to initialize the environment.
   - **Branding**: Colors and logos defined in `branding` are applied via CSS variables or a theme provider.
   - **Modules**: Features are enabled/disabled based on the `modules` object.
   - **Features**: Specific functionalities are toggled via `feature_toggles`.

## Branding

The `branding` section in `instance.json` controls the visual appearance.
- `primary_color`: Used for main actions and headers.
- `logo_url`: URL to the school's logo (place files in `/public/branding`).

The `branding/tokens.json` file maps these configuration values to design tokens used by the UI components.

## Multi-Instance Deployment

For multi-tenant setups, each school instance will have its own `instance.json` injected or mounted into the container/environment. The codebase remains the same, but the behavior and look are driven by this configuration. test
