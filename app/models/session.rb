# frozen_string_literal: true

class Session < GlobalRecord
  belongs_to :tenant

  validates :token, presence: true, uniqueness: true

  before_validation :generate_token, on: :create

  private

  def generate_token
    self.token ||= SecureRandom.urlsafe_base64(32)
  end
end
