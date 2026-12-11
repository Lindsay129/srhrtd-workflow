function hours = date_to_epoch_hours(year,month,day,hour)
% Convert a Gregorian date to hours since 1900-01-01.

hours = 0;
if year>1900
    for i=1900:(year-1)
        if mod(i,400) == 0 || (mod(i,4) == 0 && mod(i,100) ~= 0)
            yearofhour = 8784;
        else
            yearofhour = 8760;
        end
        hours = hours + yearofhour;
    end
end
if month > 1
    if mod(year,400) == 0 || (mod(year,4) == 0 && mod(year,100) ~= 0)
        monthofhour = [744,696,744,720,744,720,744,744,720,744,720,744];
    else
        monthofhour = [744,672,744,720,744,720,744,744,720,744,720,744];
    end
    for j=1:(month-1)
        hours = hours + monthofhour(j);
    end
end
if day > 1
    hours = hours + 24*(day-1);
end
hours = hours + hour;
