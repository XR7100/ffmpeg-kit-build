// The post_install block is the app's config plugin text, unchanged.
const fs = require('fs');
const fix = process.argv[2] === 'fixed';
fs.writeFileSync('Podfile', `platform :ios, '15.1'
target 'Coexist' do
  pod 'NotestreamConverter', :path => './NotestreamConverter'
  pod 'RNAudioAPI', :path => './RNAudioAPI'
end
post_install do |installer|
${fix ? fs.readFileSync('unlink.rb', 'utf8') : ''}
end
`);
