# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Venue, 'background community' do
  before do
    unless defined?(BetterTogether::BackgroundCommunityOwner)
      skip 'Needs a Community Engine version with BackgroundCommunityOwner'
    end

    configure_host_platform
  end

  let(:venue) { create(:venue) }

  it 'keeps its community out of community lists' do
    expect(venue.community).to be_background
    expect(BetterTogether::Community.foreground).not_to include(venue.community.becomes(BetterTogether::Community))
  end

  it 'still lets the venue manage memberships' do
    expect(venue.community.person_community_memberships).to respond_to(:create!)
    expect(described_class.permitted_attributes.first).to have_key(:person_community_memberships_attributes)
  end
end
