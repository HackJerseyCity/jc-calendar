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

# Create JC Planning Board agency
planning = Agency.find_or_create_by!(slug: "jc-planning-board") do |a|
  a.name = "JC Planning Board"
  a.url = "https://www.jerseycitynj.gov/cms/One.aspx?portalId=6189744&pageId=6189760"
  a.calendar_url = "https://www.jerseycitynj.gov/cms/One.aspx?portalId=6189744&pageId=6189760"
  a.documents_url = "https://data.jerseycitynj.gov/explore/dataset/planning-board-agendas-2026/information/"
  a.scrape_enabled = true
end
puts "Agency: #{planning.name} (scrape_enabled: #{planning.scrape_enabled})"

# Create Historic Preservation Commission agency
hpc = Agency.find_or_create_by!(slug: "historic-preservation-commission") do |a|
  a.name = "Historic Preservation Commission"
  a.url = "https://data.jerseycitynj.gov/explore/dataset/historic-preservation-commission-2026-meeting-dates/information/"
  a.calendar_url = "https://data.jerseycitynj.gov/api/datasets/1.0/historic-preservation-commission-2026-meeting-dates/attachments/draft_hpc_calendar_2026_pdf/"
  a.documents_url = "https://data.jerseycitynj.gov/explore/dataset/hpc-agendas-2026/information/"
  a.scrape_enabled = true
end
puts "Agency: #{hpc.name} (scrape_enabled: #{hpc.scrape_enabled})"
