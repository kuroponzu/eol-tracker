class SyncProductsJob < ApplicationJob
  queue_as :default

  REQUEST_INTERVAL_SECONDS = 0.2

  def perform(only_slugs: nil, client: Endoflife::Client.new)
    slugs = only_slugs || client.products
    Rails.logger.info("[SyncProductsJob] syncing #{slugs.size} products")

    slugs.each do |slug|
      sync_product(slug, client)
      sleep REQUEST_INTERVAL_SECONDS unless Rails.env.test?
    rescue Endoflife::Client::Error => e
      Rails.logger.warn("[SyncProductsJob] failed slug=#{slug}: #{e.message}")
    end
  end

  private

  def sync_product(slug, client)
    product = Product.find_or_initialize_by(slug: slug)
    product.name ||= slug.titleize
    product.save!

    cycles = client.cycles(slug)
    cycles.each do |raw|
      attrs = Endoflife::Normalizer.call(raw)
      cycle = product.product_cycles.find_or_initialize_by(cycle: attrs[:cycle])
      cycle.update!(attrs)
    end

    product.update!(last_synced_at: Time.current)
  end
end
