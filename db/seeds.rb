# Create admin user
admin = AdminUser.find_or_create_by!(email: "admin@jccal.org") do |u|
  u.name = "Admin"
  u.password = "changeme123"
  u.password_confirmation = "changeme123"
end
puts "Admin user: #{admin.email} (password: changeme123)"

# Create JCRA agency
jcra = Agency.find_or_create_by!(slug: "jersey-city-redevelopment-agency") do |a|
  a.name = "Jersey City Redevelopment Agency"
  a.url = "https://thejcra.org"
  a.calendar_url = "https://thejcra.org/calendar/"
  a.documents_url = "https://thejcra.org/public-documents/"
  a.scrape_enabled = true
end
puts "Agency: #{jcra.name} (scrape_enabled: #{jcra.scrape_enabled})"
