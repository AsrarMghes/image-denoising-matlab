% Run this script from any folder to regenerate only the four portfolio PNGs.
% Scores come from the verified summaries. Check them against the detailed
% measurements before creating any figures. No input images are required.
root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
makePortfolio(root);

function makePortfolio(root)
read = @(name) readtable(fullfile(root,'results',name),'TextType','string');
raw = read('AllResults.csv');
avg = read('AverageResults.csv');
levels = read('NoiseLevelResults.csv');
out = fullfile(root,'docs','figures');
if ~isfolder(out), mkdir(out); end

names = ["Mean 3x3","Mean 5x5","Gaussian","Median 3x3","Median 5x5", ...
         "Haar Hard L2","Haar Hard L3","Haar Soft L2","Haar Soft L3"];
families = ["Gaussian","Salt & Pepper"];
files = ["gaussian_noise_comparison","salt_pepper_noise_comparison"];
assert(height(unique(raw(:,1:4))) == 270 && height(raw)==270);
assert(height(avg)==18 && height(levels)==54);
% Dimensions: method, metric, noise family, strength (overall first).
scores = zeros(9,2,2,4);
strengths = zeros(2,3);
for n = 1:2
    strengths(n,:) = unique(levels.NoiseLevel(levels.NoiseType==families(n)))';
    for j = 1:4
        a = avg;
        d = raw;
        if j > 1
            x = strengths(n,j-1);
            a = levels(levels.NoiseLevel==x,:);
            d = raw(raw.NoiseLevel==x,:);
        end
        reference = zeros(9,2);
        for i = 1:9
            row = a(a.NoiseType==families(n) & a.Method==names(i),:);
            group = d(d.NoiseType==families(n) & d.Method==names(i),:);
            assert(height(row)==1 && height(group)==row.GroupCount);
            scores(i,:,n,j) = [row.mean_PSNR row.mean_SSIM];
            reference(i,:) = [mean(group.PSNR) mean(group.SSIM)];
        end
        values = scores(:,:,n,j);
        assert(all(abs(values-reference)<=1e-10,'all'));
        assert(isequal(values==max(values),reference==max(reference)));
    end
end
disp('Verified 144 means and 16 winner selections against 270 unique rows.');
p.ink = [20 40 66]/255;
p.muted = [76 96 118]/255;
p.blue = [17 103 169]/255;
p.teal = [0 126 115]/255;
p.gold = [255 189 58]/255;
p.light = [231 238 245]/255;
p.colors = [repmat(p.blue,5,1); repmat(p.teal,4,1)];
p.names = names;
p.limits = [5*ceil(max(scores(:,1,:,1),[],'all')/5) 1];
p.metrics = ["PSNR (dB)","SSIM"];
p.format = ["%.2f","%.4f"];
for n = 1:2
    comparison(out,files(n),families(n),scores(:,:,n,1),p);
end
trends(out,scores,strengths,p);
winners(out,scores,strengths,p);
end

function comparison(out,file,family,v,p)
[f,a] = sheet(780,family+" noise", ...
    "Mean quality across five images and three noise strengths",p);
cleanup = onCleanup(@() close(f));
label(a,46,145,"METHOD",16,p.muted);
% Both comparisons share zero-based scales for each metric.
limits = p.limits;
for k = 1:2
    x = 270+455*(k-1);
    label(a,x,145,p.metrics(k),20,p.ink);
    label(a,x+302,145,sprintf('0 – %g',limits(k)),16,p.muted,'right');
    for i = 1:9
        y = 202+56*(i-1)+24*(i>5);
        if k==1
            label(a,46,y,p.names(i),20,p.colors(i,:));
        end
        boxFill(a,x,y-9,302,18,p.light);
        boxFill(a,x,y-9,302*v(i,k)/limits(k),18,p.colors(i,:));
        if v(i,k)==max(v(:,k))
            boxFill(a,x+314,y-18,99,36,p.gold);
        end
        label(a,x+403,y,sprintf(p.format(k),v(i,k)),20,p.ink,'right');
    end
end
key(a,730,p);
saveSheet(f,out,file);
end

function trends(out,s,levels,p)
[f,a] = sheet(1000,"Performance by noise strength", ...
    "Each row follows one method. Higher points indicate better quality.",p);
cleanup = onCleanup(@() close(f));
label(a,42,192,"METHOD",16,p.muted);
families = ["Gaussian  |  σ","Salt & Pepper  |  density"];
for n = 1:2
    label(a,443+490*(n-1),128,families(n),22,p.ink,'center');
    for k = 1:2
        left = 238+490*(n-1)+244*(k-1);
        values = squeeze(s(:,k,n,2:4));
        allLevels = s(:,k,:,2:4);
        if k==1
            bounds = [floor(min(allLevels,[],'all')) ceil(max(allLevels,[],'all'))];
        else
            bounds = [0 1];
        end
        heading = sprintf('%s   %g–%g',p.metrics(k),bounds);
        label(a,left+83,166,heading,17,p.muted,'center');
        x = left+166*(levels(n,:)-levels(n,1))/(levels(n,end)-levels(n,1));
        for j = 1:3
            label(a,x(j),202,strengthLabel(n,levels(n,j)),16,p.ink,'center');
            boxFill(a,x(j)-0.7,226,1.4,646,p.light);
        end
        for i = 1:9
            y = 258+72*(i-1)+10*(i>5);
            color = p.colors(i,:);
            if n==1 && k==1
                label(a,42,y,p.names(i),18,color);
                boxFill(a,42,y+35,1116,1,p.light);
            end
            yy = y+25-50*(values(i,:)-bounds(1))/diff(bounds);
            line(a,x,yy,'Color',color,'LineWidth',2,'Marker','o', ...
                'MarkerSize',5,'MarkerFaceColor',color);
            best = values(i,:)==max(values,[],1);
            if any(best)
                line(a,x(best),yy(best),'LineStyle','none','Marker','o', ...
                    'MarkerSize',9,'MarkerFaceColor',p.gold,'Color',p.ink);
            end
        end
    end
end
key(a,947,p);
saveSheet(f,out,"noise_level_performance");
end

function winners(out,s,levels,p)
[f,a] = sheet(780,"Best methods by noise condition", ...
    "Highest mean score for each metric across the nine methods",p);
cleanup = onCleanup(@() close(f));
label(a,48,145,"NOISE CONDITION",16,p.muted);
for k = 1:2
    label(a,434+370*(k-1),145,p.metrics(k),20,p.ink);
end
for n = 1:2
    for j = 1:4
        y = 204+258*(n-1)+58*(j-1);
        condition = ["Gaussian","Salt & Pepper"];
        if j==1
            detail = "overall";
            boxFill(a,36,y-25,1128,50,p.light);
            boxFill(a,36,y-25,6,50,p.gold);
        else
            detail = strengthLabel(n,levels(n,j-1));
        end
        label(a,54,y,condition(n)+"   /   "+detail,20,p.ink);
        for k = 1:2
            [score,i] = max(s(:,k,n,j));
            x = 434+370*(k-1);
            label(a,x,y,p.names(i),20,p.colors(i,:));
            label(a,x+326,y,sprintf(p.format(k),score),21,p.ink,'right');
        end
    end
end
label(a,48,726,"All winning methods are classical filters. Overall rows combine all three strengths.",18,p.muted);
saveSheet(f,out,"best_methods_summary");
end

function str = strengthLabel(n,value)
if n==1
    str = sprintf('σ %g',value);
else
    str = sprintf('%g%%',value);
end
end

function [f,a] = sheet(h,heading,subtitle,p)
% Use a fixed design grid so labels and legends stay outside data marks.
f = figure('Visible','off','Color','white','Units','pixels', ...
    'Position',[20 20 1200 h],'MenuBar','none','ToolBar','none');
a = axes(f,'Position',[0 0 1 1],'XLim',[0 1200],'YLim',[0 h], ...
    'YDir','reverse','Visible','off','NextPlot','add');
boxFill(a,46,29,7,63,p.blue);
label(a,72,46,heading,32,p.ink);
label(a,72,86,subtitle,19,p.muted);
end

function key(a,y,p)
colors = [p.blue;p.teal;p.gold];
items = ["Classical filters","Haar wavelets","Best for each metric"];
for i = 1:3
    x = 46+350*(i-1);
    boxFill(a,x,y-8,16,16,colors(i,:));
    label(a,x+28,y,items(i),18,p.ink);
end
end

function label(a,x,y,str,sizePx,color,align)
if nargin<7, align='left'; end
text(a,x,y,str,'Interpreter','none','Color',color,'FontName','Arial', ...
    'FontUnits','normalized','FontSize',sizePx/a.YLim(2),'FontWeight','bold', ...
    'HorizontalAlignment',align,'VerticalAlignment','middle');
end

function boxFill(a,x,y,w,h,color)
rectangle(a,'Position',[x y w h],'FaceColor',color,'EdgeColor','none');
end

function saveSheet(f,out,name)
path = fullfile(out,name+".png");
exportgraphics(f,path,'BackgroundColor','white','Width',3000,'Units','pixels');
info = imfinfo(path);
fprintf('%s: %d x %d\n',name,info.Width,info.Height);
end
