% 在循环外创建16-APSK调制器对象
function apsk16modData  = customAPSK16Mod(symbolIndices)
    % 自定义 16APSK 星座结构：4 内圈 + 12 外圈
    % symbolIndices 范围应为 0~15

    % 内圈（半径 1，4个点）
    innerRing = 1 * exp(1j * (0:pi/2:(2*pi - pi/2)));

    % 外圈（半径 2.85，12个点）
    outerRing = 2.85 * exp(1j * (0:2*pi/12:(2*pi - 2*pi/12)));

    % 合并成星座图（共16点）
    apskConstellation = [innerRing, outerRing];

    % 符号映射：输入的 symbolIndices 是 0~15，+1 后用于索引
    apsk16modData = apskConstellation(symbolIndices + 1);
end