clear;
clc;

fs = 400e3; % 采样频率
data_len=240;%信号长度

% 生成SRRC滤波器
rolloff = 0.5;  % 滚降系数，取值0~1之间，决定频宽和陡峭程度。取值一般大于0.2。
span = 10;  % 表示截断的符号范围。span的意思是对滤波器取了几个Ts的长度（多少个符号）
sps = 4;   % 单个符号采样个数，（每个符号上几个采样点）
srrcFilter = rcosdesign(rolloff, span, sps,'sqrt'); % 当选择’sqrt’时，返回一个平方根升余弦滤波器。
 
bpsk = cell(1,1);
qpsk = cell(1,1);
psk8 = cell(1,1);
qam16 = cell(1,1);
qam64 = cell(1,1);
oqpsk = cell(1,1);
msk = cell(1,1);
gmsk = cell(1,1);
apsk16 = cell(1,1);
apsk32 = cell(1,1);

lenth = 128;
% 计算瞬态期长度
transient_length = span * sps / 2;  % 约20个采样点
required_length = lenth + transient_length;  % 需要更多样本

start_idx = transient_length + 1;
end_idx = start_idx + lenth - 1;
% R = randi([100e3,200e3]); % 随机选择码元速率
% ovs=round(fs/R); %过采样倍数
  
ovs = 4;
noise_power = 1;  % 固定噪声功率为1

%bpsk
tempbpsk=zeros(31,1000,2, lenth);
pos = 1;
for snr= -10:1:20  %31个数据
    % 根据SNR计算信号功率
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        % 生成基带信号
        data = randi([0 1], data_len, 1);
        modData = pskmod(data, 2);
        
         % 上采样和滤波
        upsampleData = upsample(modData, ovs);
        filterData = conv(upsampleData, srrcFilter, 'same');
        
        % 1. 先归一化到单位功率
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        
        % 2. 调节到目标信号功率
        filterData = filterData * sqrt(signal_power);
        
        
        % 3. 添加固定功率的AWGN噪声
        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        %跳过瞬态期
        stable_data = noisyData(start_idx:end_idx);
        
%         % 4. 截取到目标长度
%         noisyData = noisyData(1:lenth);

        tempbpsk(pos,j,1,:)=real(stable_data);
        tempbpsk(pos,j,2,:)=imag(stable_data);% 生成AWGN衰落信道
    end
    pos=pos+1;
end 
bpsk{1}=tempbpsk;

%qpsk
tempqpsk=zeros(31,1000,2, lenth);
pos = 1;
for snr=-10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        data = randi([0 3],data_len,1);
        modData = pskmod(data,4);

        upsampleData = upsample(modData, ovs);%上采样信号
        filterData = conv(upsampleData, srrcFilter, 'same');%加入SRRC滤波器
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);
        
        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);

        tempqpsk(pos,j,1,:)=real(stable_data);
        tempqpsk(pos,j,2,:)=imag(stable_data);
    end
    pos=pos+1;
end 
qpsk{1}=tempqpsk;

%8psk
temp8psk=zeros(31,1000,2, lenth);
pos = 1;
for snr=-10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        data = randi([0 7],data_len,1);
        modData = pskmod(data,8);

        upsampleData = upsample(modData, ovs);%上采样信号
        filterData = conv(upsampleData, srrcFilter, 'same');%加入SRRC滤波器
        
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);

        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);

        temp8psk(pos,j,1,:)=real(stable_data);
        temp8psk(pos,j,2,:)=imag(stable_data);
    end
    pos=pos+1;
end 
psk8{1}=temp8psk;

%16qam
temp16qam=zeros(31,1000,2, lenth);
pos = 1;
for snr=-10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        data = randi([0 1], data_len, 4);
        modData = qammod(bi2de(data), 16, 'gray', 'UnitAveragePower', true);

        upsampleData = upsample(modData, ovs);%上采样信号

        filterData = conv(upsampleData, srrcFilter, 'same');%加入SRRC滤波器

        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);
        
        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);
        
        temp16qam(pos,j,1,:)=real(stable_data);
        temp16qam(pos,j,2,:)=imag(stable_data);
    end
    pos=pos+1;
end 
qam16{1}=temp16qam;

%64qam
temp64qam=zeros(31,1000,2, lenth);
pos = 1;
for snr=-10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        data = randi([0 1], data_len, 6);
        modData = qammod(bi2de(data), 64, 'gray', 'UnitAveragePower', true);

        upsampleData = upsample(modData, ovs);%上采样信号
        filterData = conv(upsampleData, srrcFilter, 'same');%加入SRRC滤波器
        filterData = filterData / sqrt(mean(abs(filterData).^2));

        filterData = filterData * sqrt(signal_power);

        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);

        temp64qam(pos,j,1,:)=real(stable_data);
        temp64qam(pos,j,2,:)=imag(stable_data);
    end
    pos=pos+1;
end 
qam64{1}=temp64qam;

%oqpsk
tempoqpsk=zeros(31,1000,2, lenth);
pos = 1;
for snr=-10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        data = randi([0 1], data_len, 1);
        oqpskModulator = comm.OQPSKModulator('BitInput', true);
        modData = oqpskModulator(data);

        upsampleData = upsample(modData, ovs);%上采样信号
        filterData = conv(upsampleData, srrcFilter, 'same');%加入SRRC滤波器
        
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);

        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);

        tempoqpsk(pos,j,1,:)=real(stable_data);
        tempoqpsk(pos,j,2,:)=imag(stable_data);
    end
    pos=pos+1;
end 
oqpsk{1}=tempoqpsk;

%msk
tempmsk=zeros(31,1000,2, lenth);
pos = 1;
for snr=-10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        data = randi([0 1], data_len, 1); 
        mskModulator = comm.MSKModulator('BitInput', true);
        modData = mskModulator(data);

        upsampleData = upsample(modData, ovs);%上采样信号
        filterData = conv(upsampleData, srrcFilter, 'same');%加入SRRC滤波器
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);

        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);

        tempmsk(pos,j,1,:)=real(stable_data);
        tempmsk(pos,j,2,:)=imag(stable_data);
    end
    pos=pos+1;
end 
msk{1}=tempmsk;

%gmsk
tempgmsk=zeros(31,1000,2, lenth);
pos = 1;
for snr=-10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j=1:1000
        data = randi([0 1], data_len, 1); % 生成随机二进制数据序列
        gmskModulator = comm.GMSKModulator('BitInput', true);
        modData = gmskModulator(data);

        upsampleData = upsample(modData, ovs);%上采样信号
        filterData = conv(upsampleData, srrcFilter, 'same');%加入SRRC滤波器
        
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);

        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);
 
        tempgmsk(pos,j,1,:)=real(stable_data);
        tempgmsk(pos,j,2,:)=imag(stable_data);
     end
     pos=pos+1;
end 
gmsk{1}=tempgmsk;

% radii(半径比)推荐值参考（来自DVB-S2标准）
% 16APSK：[4 12],radii=[1 2.85]
% 32APSK: [4 12 16],radii=[1 2.7 4.5]


%16APSK
temp16apsk =zeros(31,1000,2,lenth);
pos = 1;
for snr = -10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j = 1:1000
        data = randi([0 1], data_len, 1);  
        symbolData = bi2de(reshape(data, 4, [])', 'left-msb');% 将比特转为整数符号
        apsk16modData = customAPSK16Mod(symbolData);  % 16APSK 星座结构：4个点内圈，12个点外圈

        upsampleData = upsample(apsk16modData, ovs);
        filterData = conv(upsampleData, srrcFilter, 'same');
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);

        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);

        temp16apsk(pos, j, 1, :) = real(stable_data);
        temp16apsk(pos, j, 2, :) = imag(stable_data);
    end
    pos = pos + 1;
end
apsk16{1} = temp16apsk;

%32APSK
temp32apsk = zeros(31,1000,2,lenth);
pos = 1;
for snr = -10:1:20
    snr_linear = 10^(snr/10);
    signal_power = noise_power * snr_linear;
    for j = 1:1000
        data = randi([0 1], data_len, 1);
        symbolData = bi2de(reshape(data, 5, [])', 'left-msb');
        % 32APSK 星座结构：4/12/16 星座点
        apsk32modData = customAPSK32Mod(symbolData);
        upsampleData = upsample(apsk32modData, ovs);
        filterData = conv(upsampleData, srrcFilter, 'same');
        filterData = filterData / sqrt(mean(abs(filterData).^2));
        filterData = filterData * sqrt(signal_power);

        noise = sqrt(noise_power/2) * (randn(size(filterData)) + 1j*randn(size(filterData)));
        noisyData = filterData + noise;
        
        stable_data = noisyData(start_idx:end_idx);

        temp32apsk(pos, j, 1, :) = real(stable_data);
        temp32apsk(pos, j, 2, :) = imag(stable_data);
    end
    pos = pos + 1;
end
apsk32{1} = temp32apsk;

save ('./bpsk.mat', 'bpsk', '-v7.3');
save ('./qpsk.mat', 'qpsk', '-v7.3');
save ('./8psk.mat', 'psk8', '-v7.3');
save ('./16qam.mat', 'qam16', '-v7.3');
save ('./64qam.mat', 'qam64', '-v7.3');
save ('./oqpsk.mat', 'oqpsk', '-v7.3');
save ('./msk.mat', 'msk', '-v7.3');
save ('./gmsk.mat', 'gmsk', '-v7.3');
save ('./16apsk.mat', 'apsk16', '-v7.3');
save ('./32apsk.mat', 'apsk32', '-v7.3');

