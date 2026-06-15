# Preview all emails at http://localhost:3000/rails/mailers/eol_mailer
class EolMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/eol_mailer/expiring
  def expiring
    EolMailer.expiring
  end
end
