{
	split($0, v, " ")
	if ( v[9] < 0.001)
		printf "\\highsig %.2f & \\highsig %.2f & \\highsig 0.00", v[3], v[6]
	else if ( v[9] < 0.05 )
		printf "\\highsig %.2f & \\highsig %.2f & \\highsig %.2f", v[3], v[6], v[9]
	else if ( v[9] < 0.10 )
		printf "\\lowsig %.2f & \\lowsig %.2f & \\lowsig %.2f", v[3], v[6], v[9]
	else 
		printf "%.2f & %.2f & %.2f", v[3], v[6], v[9]
}

