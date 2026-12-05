Gem::Specification.new do |spec|
  spec.name     = 'r-lox'
  spec.version  = '0.1.0'
  spec.summary  = 'A Lox language interpreter written in Ruby including a simple debbuger based on gdb'
  spec.authors  = %w[Jignacio14 bcespedes]
  spec.email    = ['j14castro2001@gmail.com', 'bcespedes@fi.uba.ar']
  spec.license  = 'MIT'

  spec.files       = Dir['main.rb', 'r-lox/**/*.rb']
  spec.bindir      = 'bin'
  spec.executables = ['r-lox']

  spec.required_ruby_version = '>= 3.2'
  spec.metadata['rubygems_mfa_required'] = 'true'
end
