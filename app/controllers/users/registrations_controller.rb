class Users::RegistrationsController < Devise::RegistrationsController
  # Public signup is for dental candidates only. Admins and recruiters are seeded.
  def after_sign_up_path_for(_resource)
    onboarding_path
  end

  protected

  def sign_up_params
    params.require(:user)
          .permit(:email, :password, :password_confirmation)
          .merge(role: :candidate)
  end

  def account_update_params
    params.require(:user)
          .permit(:email, :password, :password_confirmation, :current_password)
  end
end
