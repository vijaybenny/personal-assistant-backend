module Profiles
  class Service < ApplicationService
    def show
      success(
        current_user,
        message: "Profile retrieved successfully"
      )
    end

    def update(profile_params)
      current_user.update!(profile_params)
      
      success(
        current_user,
        message: "Profile updated successfully"
      )
    end
  end
end