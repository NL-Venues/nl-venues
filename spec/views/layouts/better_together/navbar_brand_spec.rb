# frozen_string_literal: true

require 'rails_helper'

# The host app renders the CE gem's navbar brand partial (no local override), so the host
# community logo is served through the same-origin ActiveStorage proxy, never a direct
# pre-signed storage URL.
RSpec.describe 'layouts/better_together/_navbar_brand' do
  let(:community) { BetterTogether::Community.find_by(host: true) || create(:better_together_community, host: true) }

  let(:src) do
    render partial: 'layouts/better_together/navbar_brand'
    Nokogiri::HTML(rendered).at_css('img')['src']
  end

  before do
    community.logo.attach(
      io: StringIO.new(Rails.root.join('app/assets/images/logos/NL-Venues.svg').read),
      filename: 'logo.svg', content_type: 'image/svg+xml'
    )
    view.extend(BetterTogether::ApplicationHelper)
    allow(view).to receive_messages(host_community: community, base_path_with_locale: '/en')
  end

  it 'is not overridden by the host app' do
    expect(Rails.root.join('app/views/layouts/better_together/_navbar_brand.html.erb')).not_to exist
  end

  it 'renders the logo via the ActiveStorage proxy route' do
    expect(src).to include('/rails/active_storage/')
  end

  it 'never emits a direct pre-signed storage URL' do
    expect(src).not_to match(/X-Amz|amazonaws/)
  end
end
