class User < ApplicationRecord
  has_many :payment_methods
end
