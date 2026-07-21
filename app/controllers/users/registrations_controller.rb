class Users::RegistrationsController < Devise::RegistrationsController
  # Keep authentication and candidate profile validation separate.  The default
  # Devise registration form supplies only credentials; profile fields belong in
  # the review step and are validated there.
  def after_sign_up_path_for(_resource)
    onboarding_path
  end

  protected

  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [])
  end
end
