ENV['APP_ENV'] = 'test'

require 'rspec'
require 'rack/test'
require_relative '../app/app' 



RSpec.describe Settings do
  it 'implements the Singleton pattern (returns the same instance)' do
    instance1 = Settings.instance
    instance2 = Settings.instance
    
    
    expect(instance1).to be(instance2)
  end

  it 'has a default volume setting' do
    expect(Settings.instance.default_volume).to eq(50)
  end
end

RSpec.describe Playlist do
  let(:playlist) { Playlist.new }

  describe '#get_next_track (Iterator Logic)' do
    it 'returns the next track in sequence' do
      first_track_id = playlist.tracks[0].id
      next_track = playlist.get_next_track(first_track_id)
      
      expect(next_track.id).to eq(2)
      expect(next_track.format).to eq('wav')
    end

    it 'loops the playlist (after the last track comes the first)' do
      last_track_id = playlist.tracks.last.id
      next_track = playlist.get_next_track(last_track_id)
      
      expect(next_track.id).to eq(1) # Return to the beginning
      expect(next_track.title).to include('Track 1')
    end

    it 'returns the first track if a non-existing ID is provided' do
      next_track = playlist.get_next_track(999)
      expect(next_track).to eq(playlist.tracks.first)
    end
  end
end

# ==========================================
# INTEGRATION TESTS: Web Routes (API) Validation
# ==========================================

RSpec.describe 'Music Player API' do
  include Rack::Test::Methods

  # Specify which application Rack::Test should test
  def app
    Sinatra::Application
  end

  it 'successfully loads the main UI page' do
    get '/'
    
    expect(last_response).to be_ok
    expect(last_response.body).to include('Ruby MVP Player')
  end

  it 'API returns the next track data in JSON format' do
    get '/api/next_track/1'
    
    expect(last_response).to be_ok
    expect(last_response.content_type).to eq('application/json')
    
    response_data = JSON.parse(last_response.body)
    
    expect(response_data['id']).to eq(2)
    expect(response_data['format']).to eq('wav')
    expect(response_data['url']).to eq('/audio/song2.wav')
  end
end