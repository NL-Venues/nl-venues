# frozen_string_literal: true

# Local and worktree runs need stable Active Record encryption keys even when credentials are not
# available (ephemeral containers, git worktrees without config/credentials/*.key). Resolution
# order: ENV, then the environment's credentials, then a fixed non-secret default (the same values
# the CE gem dummy app uses). Called from config/environments/{development,test}.rb only, so
# production keys always come from the environment or credentials.
module EncryptionDefaults
  FALLBACKS = {
    primary_key: '4f7f0d8d0e2b7c8f9a1b2c3d4e5f60714f7f0d8d0e2b7c8f9a1b2c3d4e5f6071',
    deterministic_key: '6a8b0c1d2e3f40516a8b0c1d2e3f40516a8b0c1d2e3f40516a8b0c1d2e3f4051',
    key_derivation_salt: '8c9d0e1f2a3b4c5d8c9d0e1f2a3b4c5d8c9d0e1f2a3b4c5d8c9d0e1f2a3b4c5d'
  }.freeze

  def self.apply(config, credentials)
    stored = credentials.active_record_encryption || {}
    FALLBACKS.each do |name, fallback|
      value = ENV.fetch("ACTIVE_RECORD_ENCRYPTION_#{name.to_s.upcase}", stored[name] || fallback)
      config.active_record.encryption.public_send(:"#{name}=", value)
    end
    # Allows unencrypted values to be stored in encrypted columns while transitioning.
    config.active_record.encryption.support_unencrypted_data = true
    config.active_record.encryption.extend_queries = true
  end
end
