function apsk32modData = customAPSK32Mod(symbolIndices)
    % 32APSK 星座结构: [4, 12, 16]
    % 半径比例参考 DVB-S2 标准

    % 半径设置（你可以根据需要微调）
    r1 = 1;           % 内圈
    r2 = 2.26;        % 中圈
    r3 = 4.74;        % 外圈

    % 每圈的角度间隔
    innerRing = r1 * exp(1j * (0:pi/2:(2*pi - pi/2)));            % 4 点
    middleRing = r2 * exp(1j * (0:2*pi/12:(2*pi - 2*pi/12)));     % 12 点
    outerRing = r3 * exp(1j * (0:2*pi/16:(2*pi - 2*pi/16)));      % 16 点

    % 合并成星座图
    apskConstellation = [innerRing, middleRing, outerRing];

    % 映射输入符号（0~31）
    apsk32modData = apskConstellation(symbolIndices + 1);
end
