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
t1=[0:0.1:400];%%%%%%改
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
grid on;
grid minor;
%%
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