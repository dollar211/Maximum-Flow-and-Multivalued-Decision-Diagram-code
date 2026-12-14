clear;clc
tao=[0 50 100 30];%%%%改
%lamuda10=0.00003;
%lamuda21=0.0009;  
%lamuda10_2=0.00001;
%lamuda21_2=0.0003; 
lamuda10=0.008;
lamuda21=0.009;    
lamuda10_2=0.00001;
lamuda21_2=0.0003;
%mss=load('multistatesurvivalsignature.mat');
%mss2=load('multistatesurvivalsignature2.mat'); 
%qqt=cell2mat(struct2cell(mss));
%qqw=cell2mat(struct2cell(mss2));
%% 第一阶段
t1=[0:0.1:50];%%%%%%改
x1=length(t1);
y1=zeros(1,length(t1));
%% 求多态组件的状态数量的所有可能
all=3;
matrix=[];
j=0;
for i=1:all
    j=0;
    k=all-i-j;
    matrix1=[i-1 j k];
    matrix=[matrix;matrix1];
    for j=1:all-i
        k=all-i-j;
        matrix1=[i-1 j k];
        matrix=[matrix;matrix1];
    end
end
%% 求所有可能得组合情况
aaa=2;
matrix22=[];
j=0;
for i=1:aaa
    j=0;
    k=aaa-i-j;
    matrix2=[i-1 j k];
    matrix22=[matrix22;matrix2];
    for j=1:aaa-i
        k=aaa-i-j;
        matrix2=[i-1 j k];
        matrix22=[matrix22;matrix2];
      %  end
    end
end
type11=[];
i=size(matrix,1);
k=size(matrix22,1);
for ii=1:i
    for j=1:k
            allmatrix1=[matrix(ii,:) matrix22(j,:)];
            type11=[type11;allmatrix1];
        end
    end

%% 
[rq,~]=size(type11);
for tt=1:x1
    ph0=0;
    ph1=0;
    ph2=0;
    t=t1(tt);
    if t==0
        p20=0;
        p21=0;
        p22=1;
        p10=0;
        p11=0;
        p12=1;
    else
       p20=(lamuda21_2*exp(-lamuda10_2*t)-lamuda10_2*exp(-lamuda21_2*t))./(lamuda10_2-lamuda21_2)+1;
       p22=exp(-lamuda21_2*t); 
       p10=(lamuda21*exp(-lamuda10*t)-lamuda10*exp(-lamuda21*t))./(lamuda10-lamuda21)+1;
       p12=exp(-lamuda21*t);     
       p21=(lamuda21_2./(lamuda10_2-lamuda21_2)).*(exp(-lamuda21_2*t)-exp(-lamuda10_2*t));
       p11=(lamuda21./(lamuda10-lamuda21)).*(exp(-lamuda21*t)-exp(-lamuda10*t));
    end     
  % p21=(lamuda21_2./(lamuda10_2-lamuda21_2)).*(exp(-lamuda21_2*t)-exp(-lamuda10_2*t));
   % p11=(lamuda21./(lamuda10-lamuda21)).*(exp(-lamuda21*t)-exp(-lamuda10*t));
  %  for i=1:3%%%%%%%%%%%%改(+1)
        for j=1:3%%%%改
            for k=1:4-j
                q=5-j-k;
                for w=1:2
                    for kkk=1:3-w
                        qqq=4-w-kkk;
                        l10=j-1;
                        l11=k-1;
                        l12=q-1;
                        l20=w-1;
                        l21=kkk-1;
                        l22=qqq-1;
                        fai11=fai11_num0(l10,l11,l12,l20,l21,l22);
                        fai12=fai12_num0(l10,l11,l12,l20,l21,l22);
                        fai13=fai13_num0(l10,l11,l12,l20,l21,l22);
                    if  fai11==0 
                        ph0=ph0;
                    else
                  %  m1=nchoosek(2,l1);%%%%改
                    m10=nchoosek(2,l10);
                    m11=nchoosek(2-l10,l11);
                    m12=nchoosek(2-l10-l11,l12);
                    m20=nchoosek(1,l20);
                    m21=nchoosek(1-l20,l21);
                    m22=nchoosek(1-l20-l21,l22);
                  %  m3=nchoosek(2,l3);
                   % pp1=m1*(p11^(l1))*(p10^(2-l1));%%%%改
                    pp1=m10*m11*m12*(p10^(l10))*(p11^(l11))*(p12^(l12));
                    pp2=m20*m21*m22*(p20^(l20))*(p21^(l21))*(p22^(l22));
                  %  pp3=m3*(p31^(l3))*(p30^(2-l3));
                    ph0=ph0+pp1*pp2*fai11;%%%%改
                    end
                    if  fai12==0 
                        ph1=ph1;
                    else
                %    m1=nchoosek(2,l1);%%%%改
                    m10=nchoosek(2,l10);
                    m11=nchoosek(2-l10,l11);
                    m12=nchoosek(2-l10-l11,l12);
                    m20=nchoosek(1,l20);
                    m21=nchoosek(1-l20,l21);
                    m22=nchoosek(1-l20-l21,l22);
               %     m3=nchoosek(2,l3);
              %      pp1=m1*(p11^(l1))*(p10^(2-l1));%%%%改
                    pp1=m10*m11*m12*(p10^(l10))*(p11^(l11))*(p12^(l12));
                    pp2=m20*m21*m22*(p20^(l20))*(p21^(l21))*(p22^(l22));
               %     pp3=m3*(p31^(l3))*(p30^(2-l3));
                    ph1=ph1+pp1*pp2*fai12;%%%%改
                    end
                    if  fai13==0 
                        ph2=ph2;
                    else
                 %   m1=nchoosek(2,l1);%%%%改
                    m10=nchoosek(2,l10);
                    m11=nchoosek(2-l10,l11);
                    m12=nchoosek(2-l10-l11,l12);
                    m20=nchoosek(1,l20);
                    m21=nchoosek(1-l20,l21);
                    m22=nchoosek(1-l20-l21,l22);
                 %   m3=nchoosek(2,l3);
                 %   pp1=m1*(p11^(l1))*(p10^(2-l1));%%%%改
                    pp1=m10*m11*m12*(p10^(l10))*(p11^(l11))*(p12^(l12));
                    pp2=m20*m21*m22*(p20^(l20))*(p21^(l21))*(p22^(l22));
                  %  pp3=m3*(p31^(l3))*(p30^(2-l3));
                    ph2=ph2+pp1*pp2*fai13;%%%%改
                    end
                end
            end
        end
    end 
   y11(tt)=ph0; 
  % y12(tt)=ph1;
   y13(tt)=ph2;
   y12(tt)=1-y11(tt)-y13(tt);
end
plot(t1,y11,'b-.','LineWidth',1);
hold on;
plot(t1,y12,'r-.','LineWidth',1);
hold on;
plot(t1,y13,'g-.','LineWidth',1);
hold on;
xlabel('Time(hours)','FontSize',12,'LineWidth',2)
ylabel('Reliability','FontSize',12,'LineWidth',2)
legend('h=0','h=1','h=2')
%% 第二阶段
t2=[50:1:150];%%%%%%改
x2=length(t2);
y2=zeros(1,length(t2));
%% 求所有可能得组合情况%%%%%改
matrix=[];   
       for j=1:3%%%%改
            for k=1:4-j
                q=5-j-k;
                for w=1:2
                    for kkk=1:3-w
                        qqq=4-w-kkk;
                        for jk=1:3%%%%改
                            for km=1:4-jk
                                qm=5-jk-km;
                                for wp=1:2  
                                    for kkkp=1:3-wp
                                        qqqp=4-wp-kkkp;  % 确保wp+kkkp+qqqp=4，状态数总和为2
                                        l10=j-1;
                                        l11=k-1;
                                        l12=q-1;
                                        l20=w-1;
                                        l21=kkk-1;
                                        l22=qqq-1;
                                        l10_2=jk-1;
                                        l11_2=km-1;
                                        l12_2=qm-1;
                                        l20_2=wp-1;    % 第二阶段第二类组件失效数（0/1/2）
                                        l21_2=kkkp-1;  % 第二阶段第二类组件中间数（0/1/2）
                                        l22_2=qqqp-1;
                                        matrix1=[l10 l11 l12 l20 l21 l22 l10_2 l11_2 l12_2 l20_2 l21_2 l22_2];
                                        matrix =[matrix; matrix1];
                                    end
                                end
                end
                        end
                    end
                end
            end
       end
       F_con=matrix;
%%  %%  剔除不满足时间序列的所有情况
[rk,~]=size(F_con);FT=[];
for kkt=1:rk
    FTT(kkt,:)=F_con(kkt,:);
    gd=time(FTT(kkt,:));
    FT=[FT;gd];
end
type22=FT;
%% 
[rh,~]=size(type22);
for tt=1:x2
    p2h0=0;
    p2h1=0;
    p2h2=0;
    t=t2(tt);
   % firstR1=r1(t,tao(2),tao(1));
   % R1=r1(t,tao(3),tao(2));
    firstR3=r3(t,tao(2),tao(1));
    R3=r3(t,tao(3),tao(2));
    firstR10=(lamuda21*exp(-lamuda10*tao(2))-lamuda10*exp(-lamuda21*tao(2)))./(lamuda10-lamuda21)+1;
    firstR12=exp(-lamuda21*tao(2));                 
    firstR11=(lamuda21./(lamuda10-lamuda21)).*(exp(-lamuda21*tao(2))-exp(-lamuda10*tao(2)));
    firstR20=(lamuda21_2*exp(-lamuda10_2*tao(2))-lamuda10_2*exp(-lamuda21_2*tao(2)))./(lamuda10_2-lamuda21_2)+1;
    firstR22=exp(-lamuda21_2*tao(2));                 
    firstR21=(lamuda21_2./(lamuda10_2-lamuda21_2)).*(exp(-lamuda21_2*tao(2))-exp(-lamuda10_2*tao(2)));
    for i=1:rh
        j=type22(i,:);
        l10=j(1);
        l11=j(2);
        l12=j(3);
        l20=j(4);
        l21=j(5);
        l22=j(6);
        l10_2=j(7);
        l11_2=j(8);
        l12_2=j(9);
        l20_2=j(10);
        l21_2=j(11);
        l22_2=j(12);
        fai21=fai21_num0(l10,l11,l12,l20,l21,l22,l10_2,l11_2,l12_2,l20_2,l21_2,l22_2);
        fai22=fai22_num0(l10,l11,l12,l20,l21,l22,l10_2,l11_2,l12_2,l20_2,l21_2,l22_2);
        fai23=fai23_num0(l10,l11,l12,l20,l21,l22,l10_2,l11_2,l12_2,l20_2,l21_2,l22_2);
        if fai21==0 
           p2h0=p2h0;
        else
           m10=nchoosek(2,l10);%%%%改
           m11=nchoosek(2-l10,l11);
           m12=nchoosek(2-l10-l11,l12);
           m20=nchoosek(1,l20);
           m21=nchoosek(1-l20,l21);
           m22=nchoosek(1-l20-l21,l22);
           m10_2=nchoosek(l10+l11+l12-l12_2-l11_2,l10_2);
           m11_2=nchoosek(l11+l12-l12_2,l11_2);
           m12_2=nchoosek(l12,l12_2);
           m20_2=nchoosek(l20+l21+l22-l22_2-l21_2,l20_2);
           m21_2=nchoosek(l21+l22-l22_2,l21_2);
           m22_2=nchoosek(l22,l22_2);
           firstp11=m10*m11*m12*(firstR10^(l10))*(firstR11^(l11))*(firstR12^(l12));
           firstp12=m20*m21*m22*(firstR20^(l20))*(firstR21^(l21))*(firstR22^(l22));
          % p21=m1_2*(R1^(l1_2))*((1-R1)^(l1_1-l1_2));
          p10=(lamuda21*exp(-lamuda10*(t))-lamuda10*exp(-lamuda21*(t)))./(lamuda10-lamuda21)+1;
          p12=exp(-lamuda21*(t));
          p11=(lamuda21./(lamuda10-lamuda21)).*(exp(-lamuda21*(t))-exp(-lamuda10*(t)));
          p20=(lamuda21_2*exp(-lamuda10_2*t)-lamuda10_2*exp(-lamuda21_2*t))./(lamuda10_2-lamuda21_2)+1;
          p21=(lamuda21_2./(lamuda10_2-lamuda21_2)).*(exp(-lamuda21_2*t)-exp(-lamuda10_2*t));
          p22=exp(-lamuda21_2*t); 
           p211=m10_2*m11_2*m12_2*(p10^(l10_2))*(p11^(l11_2))*(p12^(l12_2));
           p222=m20_2*m21_2*m12_2*(p20^(l20_2))*(p21^(l21_2))*(p22^(l22_2));
           p2h0=p2h0+firstp11*firstp12*p211*p222*fai21;
        end
        if fai22==0 
           p2h1=p2h1;
        else
           m10=nchoosek(2,l10);%%%%改
           m11=nchoosek(2-l10,l11);
           m12=nchoosek(2-l10-l11,l12);
           m20=nchoosek(1,l20);
           m21=nchoosek(1-l20,l21);
           m22=nchoosek(1-l20-l21,l22);
          % m10_2=nchoosek(l10+l11+l12,l10_2);
           %m11_2=nchoosek(l10+l11+l12-l10_2,l11_2);
           %m12_2=nchoosek(l10+l11+l12-l10_2-l11_2,l12_2);
           m10_2=nchoosek(l10+l11+l12-l12_2-l11_2,l10_2);
           m11_2=nchoosek(l11+l12-l12_2,l11_2);
           m12_2=nchoosek(l12,l12_2);
           m20_2=nchoosek(l20+l21+l22-l22_2-l21_2,l20_2);
           m21_2=nchoosek(l21+l22-l22_2,l21_2);
           m22_2=nchoosek(l22,l22_2);
           firstp11=m10*m11*m12*(firstR10^(l10))*(firstR11^(l11))*(firstR12^(l12));
           firstp12=m20*m21*m22*(firstR20^(l20))*(firstR21^(l21))*(firstR22^(l22));
          % p21=m1_2*(R1^(l1_2))*((1-R1)^(l1_1-l1_2));
          p10=(lamuda21*exp(-lamuda10*(t))-lamuda10*exp(-lamuda21*(t)))./(lamuda10-lamuda21)+1;
          p12=exp(-lamuda21*(t));
          p11=(lamuda21./(lamuda10-lamuda21)).*(exp(-lamuda21*(t))-exp(-lamuda10*(t)));
          p20=(lamuda21_2*exp(-lamuda10_2*t)-lamuda10_2*exp(-lamuda21_2*t))./(lamuda10_2-lamuda21_2)+1;
          p21=(lamuda21_2./(lamuda10_2-lamuda21_2)).*(exp(-lamuda21_2*t)-exp(-lamuda10_2*t));
          p22=exp(-lamuda21_2*t); 
           p211=m10_2*m11_2*m12_2*(p10^(l10_2))*(p11^(l11_2))*(p12^(l12_2));
           p222=m20_2*m21_2*m12_2*(p20^(l20_2))*(p21^(l21_2))*(p22^(l22_2));
           p2h1=p2h1+firstp11*firstp12*p211*p222*fai22;
        end
        if fai23==0 
           p2h2=p2h2;
        else
         m10=nchoosek(2,l10);%%%%改
           m11=nchoosek(2-l10,l11);
           m12=nchoosek(2-l10-l11,l12);
           m20=nchoosek(1,l20);
           m21=nchoosek(1-l20,l21);
           m22=nchoosek(1-l20-l21,l22);
           m10_2=nchoosek(l10+l11+l12-l12_2-l11_2,l10_2);
           m11_2=nchoosek(l11+l12-l12_2,l11_2);
           m12_2=nchoosek(l12,l12_2);
           m20_2=nchoosek(l20+l21+l22-l22_2-l21_2,l20_2);
           m21_2=nchoosek(l21+l22-l22_2,l21_2);
           m22_2=nchoosek(l22,l22_2);
           firstp11=m10*m11*m12*(firstR10^(l10))*(firstR11^(l11))*(firstR12^(l12));
           firstp12=m20*m21*m22*(firstR20^(l20))*(firstR21^(l21))*(firstR22^(l22));
          % p21=m1_2*(R1^(l1_2))*((1-R1)^(l1_1-l1_2));
          p10=(lamuda21*exp(-lamuda10*(t))-lamuda10*exp(-lamuda21*(t)))./(lamuda10-lamuda21)+1;
          p12=exp(-lamuda21*(t));
          p11=(lamuda21./(lamuda10-lamuda21)).*(exp(-lamuda21*(t))-exp(-lamuda10*(t)));
          p20=(lamuda21_2*exp(-lamuda10_2*t)-lamuda10_2*exp(-lamuda21_2*t))./(lamuda10_2-lamuda21_2)+1;
          p21=(lamuda21_2./(lamuda10_2-lamuda21_2)).*(exp(-lamuda21_2*t)-exp(-lamuda10_2*t));
          p22=exp(-lamuda21_2*t); 
           p211=m10_2*m11_2*m12_2*(p10^(l10_2))*(p11^(l11_2))*(p12^(l12_2));
           p222=m20_2*m21_2*m22_2*(p20^(l20_2))*(p21^(l21_2))*(p22^(l22_2));
           p2h2=p2h2+firstp11*firstp12*p211*p222*fai23;
        end
    end
   y21(tt)=p2h0; 
  % y22(tt)=p2h1;
   y23(tt)=p2h2;
   y22(tt)=1-y21(tt)-y23(tt);
end
plot(t2,y21,'b-.','LineWidth',1);
hold on;
plot(t2,y22,'r-.','LineWidth',1);
hold on;
plot(t2,y23,'g-.','LineWidth',1);
hold on;
xlabel('Time(hours)','FontSize',12,'LineWidth',2)
ylabel('Reliability','FontSize',12,'LineWidth',2)
legend('h=0','h=1','h=2')
grid on;
grid minor;
%%
function T=time(F_con)
         % F_con为12列向量：[l10,l11,l12,l20,l21,l22,l10_2,l11_2,l12_2,l20_2,l21_2,l22_2]
         if F_con(1)>F_con(7)  % 前一阶段失效数>当前阶段（不可修特性）
             F_con=[];
         elseif F_con(2)>sum(F_con(7:8))  % 前一阶段中间数>当前非完美数
             F_con=[];
         elseif F_con(3)<F_con(9)  % 前一阶段完美数<当前完美数（不可修特性）
             F_con=[];
         else 
              if F_con(4) > F_con(10)  
            F_con = [];
        % 规则2：第二类组件中间数需被当前非完美数覆盖（当前失效+中间 ≥ 前一阶段中间数）
        elseif F_con(5) > sum(F_con(10:11))  
            F_con = [];
        % 规则3：第二类组件完美数不增加（当前完美数 ≤ 前一阶段完美数）
        elseif F_con(6) < F_con(12)  
            F_con = [];
        % 所有规则满足：保留有效状态组合
        else
            F_con = F_con;
              end
         end
      T=F_con;
end
function [fai11]=fai11_num0(l10,l11,l12,l20,l21,l22)
l_1=num2str(l10);l_2=num2str(l11);l_3=num2str(l12);l_4=num2str(l20);l_5=num2str(l21);l_6=num2str(l22);
l=[l_1,l_2,l_3,l_4,l_5,l_6];
switch l
    case {'200100','200010','110100','101100',...
            '020100'}
        fai11=1;
    otherwise
        fai11=0;
end
end
function [fai12]=fai12_num0(l10,l11,l12,l20,l21,l22)
l_1=num2str(l10);l_2=num2str(l11);l_3=num2str(l12);l_4=num2str(l20);l_5=num2str(l21);l_6=num2str(l22);
l=[l_1,l_2,l_3,l_4,l_5,l_6];
switch l
    case {'200001','110010','110001','020010',...
            '011100','002100'}
        fai12=1;

    otherwise
       fai12=0;
end
end
function [fai13]=fai13_num0(l10,l11,l12,l20,l21,l22)
l_1=num2str(l10);l_2=num2str(l11);l_3=num2str(l12);l_4=num2str(l20);l_5=num2str(l21);l_6=num2str(l22);
l=[l_1,l_2,l_3,l_4,l_5,l_6];
switch l
    case {'011010','011001','101001','020001'...
            '002010','002001'}
        fai13=1;
    otherwise
       fai13=0;
end
end
function [fai21]=fai21_num0(l10,l11,l12,l20,l21,l22,l10_2,l11_2,l12_2,l20_2,l21_2,l22_2)
l_1=num2str(l10);l_2=num2str(l11);l_3=num2str(l12);l_4=num2str(l20);l_5=num2str(l21);l_6=num2str(l22);
l_7=num2str(l10_2);l_8=num2str(l11_2);l_9=num2str(l12_2);
l_10=num2str(l20_2);l_11=num2str(l21_2);l_12=num2str(l22_2);
l=[l_1,l_2,l_3,l_4,l_5,l_6,l_7,l_8,l_9,l_10,l_11,l_12];
switch l
    case {'200100200100','200010200010','200010200100','200001200001',...
            '200001200010','200001200100','110100110100','110100200100',...
            '110010200010','110010110100','110010200100',...
            '110001200001','110001110100',...
            '110001200010','110001200100','101100101100','101100110100',...
            '101100200100','101010101100',...
            '101010200010','101010110100','101010200100',...
            '101001200001','101001101100',...
            '101001110100','101001200010','101001200100',...
            '020100020100','020100110100','020100200100',...
            '020010110100','020010020100','020010200010','020010200100',...
            '020001110100',...
            '020001020100','020001200001','020001200010',...
            '020001200100','011100011100','011100110100','011100200100',...
            '011010110100','011010200010',...
            '011010200100',...
            '011001110100','011001200001','011001200010','011001200100',...
            '011001011100','002100002100','002100011100',...
            '002100101100','002100110100','002100200100','002010200010',...
            '002010002100','002010011100','002010101100','002010110100',...
            '002010200100','002001200001','002001200010','002001002100',...
            '002001011100','002001101100','002001110100','002001200100'}
    fai21=1;
otherwise
    fai21=0;
end
end
function [fai22]=fai22_num0(l10,l11,l12,l20,l21,l22,l10_2,l11_2,l12_2,l20_2,l21_2,l22_2)
l_1=num2str(l10);l_2=num2str(l11);l_3=num2str(l12);l_4=num2str(l20);l_5=num2str(l21);l_6=num2str(l22);
l_7=num2str(l10_2);l_8=num2str(l11_2);l_9=num2str(l12_2);
l_10=num2str(l20_2);l_11=num2str(l21_2);l_12=num2str(l22_2);
l=[l_1,l_2,l_3,l_4,l_5,l_6,l_7,l_8,l_9,l_10,l_11,l_12];
switch l
    case {'110010110010','110001110001','110001110010','101010101010',...
            '101010110010','101001101001','101001110001','101001101010',...
            '101001110010','020010110010','020001110001','020001020001',...
            '020001110010','020001020010','011010011010','011010110010',...
            '011001110001','011001110010','011001011010','002010002010',...
            '002010011010','002010101010','002010110010','002001101001',...
            '002001110001','002001002010','002001011010','002001101010',...
            '002001110010'}
        fai22=1;
    otherwise
       fai22=0;
end
end
function [fai23]=fai23_num0(l10,l11,l12,l20,l21,l22,l10_2,l11_2,l12_2,l20_2,l21_2,l22_2)
l_1=num2str(l10);l_2=num2str(l11);l_3=num2str(l12);l_4=num2str(l20);l_5=num2str(l21);l_6=num2str(l22);
l_7=num2str(l10_2);l_8=num2str(l11_2);l_9=num2str(l12_2);
l_10=num2str(l20_2);l_11=num2str(l21_2);l_12=num2str(l22_2);
l=[l_1,l_2,l_3,l_4,l_5,l_6,l_7,l_8,l_9,l_10,l_11,l_12];
switch l
    case {'011001011001','002001002001','002001011001'}
        fai23=1;
    otherwise
       fai23=0;
end
end

%% 
function obs1=F1(t,tao)
         c=min(t,tao);
         eta=1500;
         beta=3;
         obs1=wblcdf(c,eta,beta);
end
%% 
function R12=r1(t,tao1,tao2)
         eta=1500;
         beta=3;
         FK1=1-F1(t,tao1);
         FK2=1-wblcdf(tao2,eta,beta);
         R12=FK1/FK2;
end
%% 
function obs3=F3(t,tao)
         c=min(t,tao);
         eta=10000;
         beta=3;
         obs3=wblcdf(c,eta,beta);
end
%% 
function R32=r3(t,tao1,tao2)
         eta=10000;
         beta=3;
         FK1=1-F3(t,tao1);
         FK2=1-wblcdf(tao2,eta,beta);
         R32=FK1/FK2;
end