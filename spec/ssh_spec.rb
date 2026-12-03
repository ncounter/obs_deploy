# frozen_string_literal: true

RSpec.describe ObsDeploy::SSH do
  describe '.new' do
    context 'default parameters' do
      subject { described_class.new }

      it { expect(subject.user).to eq('root') }
      it { expect(subject.server).to eq('localhost') }
      it { expect(subject.build_command).to eq(['ssh', '-tt', 'root@localhost']) }
    end

    context 'passing port 22' do
      subject { described_class.new(port: 22) }
      it { expect(subject.build_command).to eq(['ssh', '-tt', 'root@localhost']) }
    end

    context 'passing custom port' do
      subject { described_class.new(port: 2222) }

      it { expect(subject.port).to eq(2222) }
      it { expect(subject.build_command).to eq(['ssh', '-tt', 'root@localhost', '-p', '2222']) }
    end
  end

  describe '#run' do
    subject(:ssh) { described_class.new }

    it 'calls Cheetah.run with the full ssh command' do
      expect(Cheetah).to receive(:run).with(
        ['ssh', '-tt', 'root@localhost', 'status', 'obs-api-support.target'],
        logger: anything
      )
      ssh.run(['status', 'obs-api-support.target'])
    end

    context 'with custom server and port' do
      subject(:ssh) { described_class.new(server: 'example.com', port: 2222) }

      it 'builds the command with server and port' do
        expect(Cheetah).to receive(:run).with(
          ['ssh', '-tt', 'root@example.com', '-p', '2222', 'refresh'],
          logger: anything
        )
        ssh.run(['refresh'])
      end
    end
  end
end
