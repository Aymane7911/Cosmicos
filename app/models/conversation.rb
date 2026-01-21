class Conversation < ApplicationRecord
  has_many :messages, dependent: :destroy
  
  before_create :generate_session_id
  
  private
  
  def generate_session_id
    self.session_id = SecureRandom.uuid
  end
end