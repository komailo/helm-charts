require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

def render(chart, values, error: nil)
  output, stderr, status = Open3.capture3(
    "helm", "template", "test-secrets", chart, "-n", "apps", "-f", "-",
    stdin_data: YAML.dump(values)
  )
  if error
    abort "Expected #{error.inspect}, got #{stderr.inspect}" unless !status.success? && stderr.include?(error)
    return
  end

  abort stderr unless status.success?
  YAML.load_stream(output).to_h do |manifest|
    metadata = manifest.fetch("metadata")
    [[metadata.fetch("namespace"), metadata.fetch("name")], manifest]
  end
end

chart = File.expand_path("../charts/sealed-secrets-manager", __dir__)
registry = {
  "name" => "ghcr-pull-secret",
  "encryptedData" => { ".dockerconfigjson" => "AgRegistry" },
  "template" => { "type" => "kubernetes.io/dockerconfigjson" }
}
second_registry = registry.merge("namespace" => "monitoring")
legacy = { "type" => "AgType", "encryptedData" => "AgData" }
values = {
  "sealed-secrets-manager" => {
    "secrets" => [registry, second_registry],
    "app-credentials" => legacy
  }
}

Dir.mktmpdir do |parent|
  dependency = YAML.load_file(File.join(chart, "Chart.yaml")).slice("name", "version")
  File.write(File.join(parent, "Chart.yaml"), YAML.dump({
    "apiVersion" => "v2",
    "name" => "parent",
    "version" => "0.1.0",
    "dependencies" => [dependency]
  }))
  FileUtils.mkdir_p(File.join(parent, "charts"))
  FileUtils.cp_r(chart, File.join(parent, "charts"))

  direct = render(chart, values)
  abort "Dependency rendered different resources" unless render(parent, values) == direct
  abort "Expected three SealedSecrets" unless direct.size == 3
  %w[apps monitoring].each do |namespace|
    secret = direct.fetch([namespace, "ghcr-pull-secret"])
    expected_spec = registry.slice("encryptedData", "template")
    abort "Incorrect registry SealedSecret in #{namespace}" unless secret["spec"] == expected_spec
  end

  legacy_resource = direct.fetch(["apps", "app-credentials"])
  expected_legacy = {
    "apiVersion" => "bitnami.com/v1alpha1",
    "kind" => "SealedSecret",
    "metadata" => { "name" => "app-credentials", "namespace" => "apps" },
    "spec" => { "encryptedData" => legacy }
  }
  abort "Legacy SealedSecret changed" unless legacy_resource == expected_legacy

  legacy_secrets_name = { "sealed-secrets-manager" => { "secrets" => legacy } }
  abort "Legacy Secret named secrets failed" unless render(parent, legacy_secrets_name).fetch(["apps", "secrets"])["spec"] == expected_legacy["spec"]

  top_level = render(chart, { "secrets" => [registry] })
  abort "Standalone list rendered differently" unless top_level == direct.slice(["apps", "ghcr-pull-secret"])

  render(chart, { "secrets" => [registry, registry.merge("namespace" => "apps")] },
         error: "duplicate Secret \"apps/ghcr-pull-secret\"")
  render(chart, { "secrets" => [registry.merge("encryptedData" => {})] },
         error: "encryptedData must be a non-empty map")
  render(chart, { "secrets" => [registry.merge("encryptedData" => { ".dockerconfigjson" => "" })] },
         error: "must contain a non-empty ciphertext string")
end

puts "Sealed Secrets Manager rendering checks passed"
