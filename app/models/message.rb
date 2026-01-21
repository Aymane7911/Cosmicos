# app/models/message.rb
class Message < ApplicationRecord
  belongs_to :conversation
  
  validates :role, inclusion: { in: %w[user assistant] }
  validates :content, presence: true
  
  broadcasts_to :conversation
end