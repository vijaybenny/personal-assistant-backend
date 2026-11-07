namespace :users do
  desc "Create a user"
  task create: :environment do
    print "Email: "
    email = ENV["EMAIL"] || STDIN.gets.chomp

    password = ENV["PASSWORD"]

    unless password
      print "Password: "
      password = STDIN.noecho(&:gets).chomp
      puts
    end

    user = User.new(
      email: email,
      password: password,
      password_confirmation: password
    )

    if user.save
      puts "User created successfully: #{user.email}"
    else
      puts "Failed to create user:"
      user.errors.full_messages.each { |error| puts "- #{error}" }
    end
  end
end