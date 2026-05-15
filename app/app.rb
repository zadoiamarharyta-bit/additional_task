require 'sinatra'
require 'singleton'
require 'json'

class Settings
  include Singleton

  attr_accessor :default_volume, :theme, :blocked_artists

  def initialize
    @default_volume = 50
    @theme = 'dark'
    @blocked_artists = ['nickelback']
  end
end

class Track
  attr_reader :id, :title, :artist, :format, :url

  def initialize(id, title, artist, format, url)
    @id = id
    @title = title
    @artist = artist
    @format = format
    @url = url
  end
end

module TrackFilterable
  def playable_tracks
    blocked = Settings.instance.blocked_artists.map(&:downcase)

    @tracks.reject do |track|
      blocked.include?(track.artist.downcase)
    end
  end
end

class Playlist
  include TrackFilterable

  attr_reader :tracks

  
  DEFAULT_TRACKS = [
    Track.new(1, "Track 1 - MP3", "Eminem", "mp3", "/audio/song1.mp3"),
    Track.new(2, "Photograph", "Nickelback", "wav", "/audio/song2.wav"),
    Track.new(3, "Track 3 - FLAC", "Queen", "flac", "/audio/song3.flac")
  ]

  def initialize(tracks = DEFAULT_TRACKS)
    @tracks = tracks
  end

  def add_track(track)
    @tracks << track
  end

  def remove_track(track_id)
    @tracks.reject! { |track| track.id == track_id }
  end

  def get_next_track(current_id)
    current_index = @tracks.find_index { |t| t.id == current_id } || -1
    next_index = (current_index + 1) % @tracks.length

    @tracks[next_index]
  end
end

class User
  attr_reader :id, :username

  def initialize(id, username)
    @id = id
    @username = username
  end
end

class UserFavorites
  def initialize
    @favorite_tracks = []
  end

  def add(track)
    @favorite_tracks << track unless favorite?(track.id)
  end

  def remove(track_id)
    @favorite_tracks.reject! { |track| track.id == track_id }
  end

  def all
    @favorite_tracks
  end

  def favorite?(track_id)
    @favorite_tracks.any? { |track| track.id == track_id }
  end
end

class AudioPlayer
  def play(track)
    raise NotImplementedError
  end
end

class Mp3Player < AudioPlayer
  def play(track)
    "Playing MP3: #{track.title}"
  end
end

class FlacPlayer < AudioPlayer
  def play(track)
    "Playing FLAC: #{track.title}"
  end
end
class ReportSender
  def initialize(report, account)
    @report = report
    @account = account
  end

  def send_report
    Mailer.deliver(
      from: 'foo@bar.com',
      to: @account.email,
      subject: 'Report',
      body: @report
    )
  end
end

class ReportGenerator
  def initialize(data)
    @data = data
  end

  def generate
    @data.map { |row| "User: #{row.user} action: #{row.action} date: #{row.created_at}"
    }.join("\n")
  end
end

report = ReportGenerator.new(data).generate
ReportSender.new(report, account).send_report
tracks = [
  Track.new(1, "Track 1 - MP3", "Eminem", "mp3", "/audio/song1.mp3"),
  Track.new(2, "Photograph", "Nickelback", "wav", "/audio/song2.wav"),
  Track.new(3, "Track 3 - FLAC", "Queen", "flac", "/audio/song3.flac")
]

GLOBAL_PLAYLIST = Playlist.new(tracks)

USER = User.new(1, "Margarita")
USER_FAVORITES = UserFavorites.new

get '/' do
  @settings = Settings.instance
  @tracks = GLOBAL_PLAYLIST.playable_tracks
  @first_track = @tracks.first

  erb :index
end

get '/api/next_track/:id' do
  content_type :json

  next_track = GLOBAL_PLAYLIST.get_next_track(params[:id].to_i)

  {
    id: next_track.id,
    title: next_track.title,
    artist: next_track.artist,
    url: next_track.url,
    format: next_track.format
  }.to_json
end

post '/api/favorites/:id' do
  content_type :json

  track = GLOBAL_PLAYLIST.tracks.find do |t|
    t.id == params[:id].to_i
  end

  USER_FAVORITES.add(track) if track

  {
    message: 'Track added to favorites'
  }.to_json
end

get '/api/favorites' do
  content_type :json

  USER_FAVORITES.all.map do |track|
    {
      id: track.id,
      title: track.title,
      artist: track.artist
    }
  end.to_json
end