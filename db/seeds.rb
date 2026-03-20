# db/seeds.rb
# Run: rails db:seed
# Creates 3 sample tenants + sample farmers/lots for the commission agent

puts "=== Seeding global tenants ==="

tenants = [
  {
    name:     "BT Patil Commission Agency",
    slug:     "btp",
    role:     "commission_agent",
    email:    "btp@arhat.local",
    phone:    "9900000001",
    address:  "APMC Yard, Byadgi, Haveri 581106",
    password: "password123"
  },
  {
    name:     "SVK Traders",
    slug:     "svk",
    role:     "trader",
    email:    "svk@arhat.local",
    phone:    "9900000002",
    address:  "Market Road, Byadgi",
    password: "password123"
  },
  {
    name:     "NDA Cold Storage",
    slug:     "nda",
    role:     "cold_storage",
    email:    "nda@arhat.local",
    phone:    "9900000003",
    address:  "NH-48, Byadgi",
    password: "password123"
  }
]

tenants.each do |attrs|
  t = Tenant.find_or_initialize_by(slug: attrs[:slug])
  t.assign_attributes(attrs)
  t.save!
  puts "  ✓ #{t.name} (#{t.role}) — #{t.email}"
end

puts "\n=== Seeding BTP tenant database ==="

btp = Tenant.find_by!(slug: "btp")

# Ensure tenant DB directory
FileUtils.mkdir_p(Rails.root.join("storage/tenants"))

ActiveRecord::Tenanted.with_tenant("btp") do
  # Run tenant migrations
  ActiveRecord::MigrationContext.new(
    Rails.root.join("db/migrate").to_s,
    ActiveRecord::Base.connection.schema_migration
  ).migrate

  # Sample farmers
  farmers_data = [
    { name: "Ramappa B Patil",   phone: "9845100001", village: "Rattihalli",  taluk: "Byadgi",    district: "Haveri" },
    { name: "Shivappa K Lamani", phone: "9845100002", village: "Chikkerur",   taluk: "Byadgi",    district: "Haveri" },
    { name: "Basavanna Nayak",   phone: "9845100003", village: "Motebennur",  taluk: "Ranebennur", district: "Haveri" },
    { name: "Erappa H Guded",    phone: "9845100004", village: "Kuknoor",     taluk: "Yelburga",  district: "Koppal" },
    { name: "Mallikarjun Patil", phone: "9845100005", village: "Savanur",     taluk: "Savanur",   district: "Haveri" },
  ]

  farmers_data.each_with_index do |attrs, i|
    farmer = Farmer.find_or_create_by!(phone: attrs[:phone]) do |f|
      f.assign_attributes(attrs)
    end

    # Add a lot for each farmer
    lot_number = "LOT-2024-%03d" % (i + 1)
    next if Lot.exists?(lot_number: lot_number, farmer: farmer)

    lot = farmer.lots.create!(
      lot_number:   lot_number,
      arrival_date: Date.today - i.days,
      status:       Lot::STATUSES.sample,
      vehicle_number: "KA 25 AB #{1000 + i}",
      source_market: "Byadgi APMC"
    )

    # Add 2-3 lot items per lot
    varieties = LotItem::VARIETIES.sample(rand(2..3))
    varieties.each do |variety|
      lot.lot_items.create!(
        variety:   variety,
        grade:     LotItem::GRADES.sample,
        bags:      rand(50..300),
        weight_kg: rand(2500.0..15000.0).round(2)
      )
    end

    puts "  ✓ Farmer: #{farmer.name} → #{lot.lot_number} (#{lot.lot_items.sum(:bags)} bags)"
  end
end

puts "\n✅ Seeds complete!"
puts "\nLogin credentials (all passwords: password123):"
puts "  Commission Agent : btp@arhat.local"
puts "  Trader           : svk@arhat.local"
puts "  Cold Storage     : nda@arhat.local"
